#!/bin/bash
set -e
mkdir -p "$(dirname "app/src/main/java/com/example/ytmp3/ConvertService.kt")"
cat > "app/src/main/java/com/example/ytmp3/ConvertService.kt" <<'EOF_4_1'
package com.example.ytmp3

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.ContentValues
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.Uri
import android.os.IBinder
import android.os.PowerManager
import android.provider.MediaStore
import androidx.core.app.NotificationCompat
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import java.io.File
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.atomic.AtomicInteger

class ConvertService : Service() {

    companion object {
        const val EXTRA_URLS = "urls"
        const val EXTRA_PLAYLIST = "playlist"
        const val EXTRA_SKIP = "skip"
        const val EXTRA_WORKERS = "workers"
        const val EXTRA_RETRY = "retry"
        const val EXTRA_FAST = "fast"
        const val ACTION_STOP = "com.example.ytmp3.STOP"
        const val CHANNEL = "convert"
        const val NOTIF_ID = 1
        const val DONE_NOTIF_ID = 2
        const val PROCESS_ID = "tdg_convert"
        const val LIST_PROCESS_ID = "tdg_list"
        const val MAX_WORKERS = 4
        const val SEP = "@@@"
        const val BOT_TEXT = "YouTube cere verificare anti-bot pentru rețeaua ta (nu e o problemă a aplicației). Încearcă alt tip de rețea sau așteaptă puțin.\n\n"
        @Volatile var working = false
    }

    private class Saved(val name: String, val uri: Uri)

    @Volatile private var cancelled = false
    @Volatile private var skipDup = true
    @Volatile private var fastMode = false
    @Volatile private var level = 0
    @Volatile private var lastErr = ""
    @Volatile private var pauseUntil = 0L
    @Volatile private var botStreak = 0
    @Volatile private var blocked = false
    @Volatile private var baseMsg = ""
    private val botLock = Any()
    private val seen = java.util.Collections.synchronizedSet(HashSet<String>())
    private val badLinks = AtomicInteger(0)
    private val pendingListings = AtomicInteger(0)
    private val listLock = Any()

    override fun onBind(intent: Intent?): IBinder? = null

    private fun killProcess(id: String) {
        try {
            YoutubeDL.getInstance().destroyProcessById(id)
        } catch (e: Throwable) {
            // nu e nimic de oprit
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            cancelled = true
            killProcess(PROCESS_ID)
            killProcess(LIST_PROCESS_ID)
            for (w in 0 until MAX_WORKERS) killProcess(PROCESS_ID + "_" + w)
            if (!working) {
                JobState.running = false
                JobState.changed()
                stopSelf()
            }
            return START_NOT_STICKY
        }

        createChannel()
        startForeground(
            NOTIF_ID,
            buildNotif("Se pornește...", 0, true),
            ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
        )

        val urls = intent?.getStringArrayListExtra(EXTRA_URLS)
        val playlist = intent?.getBooleanExtra(EXTRA_PLAYLIST, false) ?: false
        val skip = intent?.getBooleanExtra(EXTRA_SKIP, true) ?: true
        val retry = intent?.getBooleanExtra(EXTRA_RETRY, false) ?: false
        val fast = intent?.getBooleanExtra(EXTRA_FAST, false) ?: false
        val workers = (intent?.getIntExtra(EXTRA_WORKERS, 3) ?: 3).coerceIn(1, MAX_WORKERS)
        if (urls == null || urls.isEmpty()) {
            if (!working) stopSelf()
            return START_NOT_STICKY
        }

        if (working) {
            // O conversie rulează deja: adăugăm linkurile noi la finalul listei.
            skipDup = skip
            fastMode = fast
            pendingListings.incrementAndGet()
            Thread { addUrls(urls, playlist, retry) }.start()
            return START_NOT_STICKY
        }

        cancelled = false
        skipDup = skip
        fastMode = fast
        working = true
        Thread { runJob(urls, playlist, workers, retry) }.start()
        return START_NOT_STICKY
    }

    private fun createChannel() {
        val ch = NotificationChannel(CHANNEL, "Conversii", NotificationManager.IMPORTANCE_LOW)
        getSystemService(NotificationManager::class.java).createNotificationChannel(ch)
    }

    private fun openIntent(): PendingIntent {
        val i = Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
        return PendingIntent.getActivity(this, 0, i, PendingIntent.FLAG_IMMUTABLE)
    }

    private fun buildNotif(text: String, pct: Int, indeterminate: Boolean): Notification {
        val stop = PendingIntent.getService(
            this, 1,
            Intent(this, ConvertService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_IMMUTABLE
        )
        return NotificationCompat.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_notif)
            .setContentTitle("TDG YT CONVERT  " + pct + "%")
            .setContentText(text)
            .setContentIntent(openIntent())
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setProgress(100, pct, indeterminate)
            .addAction(0, "OPREȘTE", stop)
            .build()
    }

    private fun notifyDone(text: String) {
        val n = NotificationCompat.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_notif)
            .setContentTitle("TDG YT CONVERT")
            .setContentText(text)
            .setContentIntent(openIntent())
            .setAutoCancel(true)
            .build()
        getSystemService(NotificationManager::class.java).notify(DONE_NOTIF_ID, n)
    }

    // Anunță interfața și actualizează notificarea.
    private fun push() {
        JobState.changed()
        val list = JobState.items
        val idx = JobState.current
        val text = if (idx in list.indices) {
            val total = list.count { it.state != SongItem.REMOVED }
            val done = list.count {
                it.state == SongItem.DONE || it.state == SongItem.ERROR || it.state == SongItem.SKIPPED
            }
            "" + done + "/" + total + " · " + list[idx].title
        } else {
            JobState.message
        }
        val pct = JobState.overallPercent()
        getSystemService(NotificationManager::class.java)
            .notify(NOTIF_ID, buildNotif(text, pct, list.isEmpty()))
    }

    // La reîncercare, o melodie poate fi adăugată din nou chiar dacă a mai fost în listă.
    private fun register(id: String, force: Boolean): Boolean {
        return if (force) {
            seen.add(id)
            true
        } else {
            seen.add(id)
        }
    }

    // Adaugă linkuri noi în timp ce conversia curentă continuă.
    private fun addUrls(urls: List<String>, playlist: Boolean, force: Boolean) {
        var added = 0
        try {
            synchronized(listLock) {
                for (u in urls) {
                    if (cancelled) break
                    try {
                        for (s in fetchList(u, playlist, LIST_PROCESS_ID)) {
                            if (register(s.id, force)) {
                                if (skipDup && alreadyDownloaded(s.id)) s.state = SongItem.SKIPPED
                                JobState.items.add(s)
                                added++
                            }
                        }
                    } catch (e: Exception) {
                        if (cancelled) break
                        badLinks.incrementAndGet()
                    }
                }
            }
            JobState.message = if (added > 0) {
                "Adăugate " + added + " melodii în coadă"
            } else {
                "Nimic nou de adăugat (linkuri invalide sau deja în listă)"
            }
            push()
        } finally {
            pendingListings.decrementAndGet()
        }
    }

    private fun runJob(urls: List<String>, playlist: Boolean, workers: Int, force: Boolean) {
        val pm = getSystemService(POWER_SERVICE) as PowerManager
        val wl = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "ytmp3:job")
        wl.acquire(6 * 60 * 60 * 1000L)
        val dir = File(cacheDir, "dl")
        val savedC = AtomicInteger(0)
        val failedC = AtomicInteger(0)
        val skippedC = AtomicInteger(0)
        var finalMsg = ""
        try {
            YoutubeDL.getInstance().init(application)
            FFmpeg.getInstance().init(application)

            val list = CopyOnWriteArrayList<SongItem>()
            seen.clear()
            badLinks.set(0)
            lastErr = ""
            botStreak = 0
            blocked = false
            pauseUntil = 0L
            JobState.items = list
            JobState.current = -1
            JobState.message = "Se citește lista..."
            push()

            // Citește toate linkurile și combină melodiile într-o singură listă.
            for ((n, u) in urls.withIndex()) {
                if (cancelled) break
                JobState.message = "Se citesc linkurile " + (n + 1) + "/" + urls.size + "..."
                push()
                try {
                    for (s in fetchList(u, playlist, PROCESS_ID)) {
                        if (register(s.id, force)) {
                            if (skipDup && alreadyDownloaded(s.id)) s.state = SongItem.SKIPPED
                            list.add(s)
                        }
                    }
                } catch (e: Exception) {
                    if (cancelled) break
                    badLinks.incrementAndGet()
                }
            }
            if (cancelled) throw Exception("Oprit")
            if (list.isEmpty() && pendingListings.get() == 0) {
                throw Exception("Nu am găsit nicio melodie la linkurile date")
            }

            val effWorkers = if (list.size > 40) minOf(workers, 2) else workers
            baseMsg = "Se descarcă " + list.size + " melodie(i), câte " + effWorkers + " odată..."
            JobState.message = baseMsg
            push()

            // Mai mulți lucrători iau melodii din aceeași listă, în paralel.
            // Linkurile adăugate între timp apar la final și sunt preluate automat.
            val nextIdx = AtomicInteger(0)
            val active = AtomicInteger(0)
            val claimLock = Any()
            val threads = ArrayList<Thread>()
            for (w in 0 until effWorkers) {
                val t = Thread {
                    val wdir = File(dir, "w" + w)
                    while (!cancelled && !blocked) {
                        waitIfPaused()
                        if (cancelled || blocked) break
                        var claim = -1
                        var finished = false
                        synchronized(claimLock) {
                            if (nextIdx.get() < list.size) {
                                claim = nextIdx.getAndIncrement()
                                active.incrementAndGet()
                            } else if (pendingListings.get() == 0 && active.get() == 0) {
                                finished = true
                            }
                            Unit
                        }
                        if (claim >= 0) {
                            val item = list[claim]
                            try {
                                val st = item.state
                                if (st == SongItem.SKIPPED) {
                                    skippedC.incrementAndGet()
                                    JobState.changed()
                                } else if (item.tryChange(SongItem.WAITING, SongItem.DOWNLOADING)) {
                                    JobState.current = claim
                                    item.percent = 0
                                    push()
                                    try {
                                        wdir.deleteRecursively()
                                        wdir.mkdirs()
                                        downloadOne(item, wdir, PROCESS_ID + "_" + w)
                                        item.state = SongItem.DONE
                                        item.percent = 100
                                        savedC.incrementAndGet()
                                        botStreak = 0
                                    } catch (e: Exception) {
                                        if (cancelled) {
                                            item.state = SongItem.WAITING
                                            item.percent = 0
                                        } else {
                                            val raw = (e.message ?: e.toString()).take(2000)
                                            item.errorMsg = if (isBot(raw)) BOT_TEXT + raw else raw
                                            lastErr = item.errorMsg
                                            item.state = SongItem.ERROR
                                            failedC.incrementAndGet()
                                        }
                                    }
                                    push()
                                    if (!cancelled && !blocked) {
                                        Thread.sleep((1500..3500).random().toLong())
                                    }
                                } else {
                                    // eliminată din coadă între timp
                                    JobState.changed()
                                }
                            } finally {
                                active.decrementAndGet()
                            }
                        } else if (finished) {
                            break
                        } else {
                            Thread.sleep(300)
                        }
                    }
                }
                threads.add(t)
                t.start()
            }
            for (t in threads) t.join()

            val saved = savedC.get()
            val failed = failedC.get()
            val skipped = skippedC.get()
            val bad = if (badLinks.get() > 0) " · " + badLinks.get() + " link(uri) nevalide" else ""
            val sk = if (skipped > 0) ", " + skipped + " sărite (existau deja)" else ""
            val errTxt = if (failed > 0 && lastErr.isNotEmpty()) {
                "\nUltima eroare: " + lastErr.take(200)
            } else {
                ""
            }
            finalMsg = when {
                cancelled -> "Oprit. Salvate: $saved"
                blocked -> "YouTube a blocat temporar cererile (verificare anti-bot). Salvate: $saved. Încearcă mai târziu sau schimbă rețeaua (Wi-Fi sau date mobile), apoi apasă CONVERT din nou. Melodiile deja salvate se sar."
                failed > 0 -> "Gata: $saved salvate" + sk + ", $failed eșuate" + bad + errTxt
                else -> "Gata: $saved salvate în Music/" + MediaUtil.ROOT + sk + bad
            }
        } catch (e: Exception) {
            finalMsg = if (cancelled) "Oprit" else "Eroare: " + e.message
        } finally {
            JobState.message = finalMsg
            JobState.running = false
            working = false
            JobState.changed()
            dir.deleteRecursively()
            if (wl.isHeld) wl.release()
            stopForeground(STOP_FOREGROUND_REMOVE)
            notifyDone(finalMsg)
            stopSelf()
        }
    }

    // Citește lista completă (id, playlist, titlu) fără să descarce nimic.
    private fun fetchList(url: String, playlist: Boolean, processId: String): List<SongItem> {
        val req = YoutubeDLRequest(url)
        req.addOption(if (playlist) "--yes-playlist" else "--no-playlist")
        req.addOption("--flat-playlist")
        req.addOption("-i")
        req.addOption("--print", "%(id)s" + SEP + "%(playlist_title|)s" + SEP + "%(title)s")
        val out = YoutubeDL.getInstance().execute(req, processId) { _, _, _ -> }.out
        val idRegex = Regex("^[A-Za-z0-9_-]{11}$")
        val result = ArrayList<SongItem>()
        for (raw in out.split("\n")) {
            val line = raw.trim()
            if (line.length < 16 || line.substring(11, 14) != SEP) continue
            val id = line.substring(0, 11)
            if (!idRegex.matches(id)) continue
            val rest = line.substring(14)
            val cut = rest.indexOf(SEP)
            if (cut < 0) continue
            val pl = rest.substring(0, cut).trim()
            val title = rest.substring(cut + 3).trim().ifEmpty { id }
            result.add(SongItem(id, title, if (pl == "NA") "" else pl))
        }
        return result
    }

    private fun isBot(msg: String): Boolean {
        return msg.contains("Sign in to confirm", ignoreCase = true) ||
            msg.contains("not a bot", ignoreCase = true)
    }

    // YouTube a cerut verificare: facem pauză, tot mai lungă, apoi oprim lista dacă se repetă.
    private fun botHit() {
        synchronized(botLock) {
            botStreak++
            val secs = when {
                botStreak <= 1 -> 60L
                botStreak == 2 -> 120L
                botStreak == 3 -> 300L
                else -> 600L
            }
            val until = System.currentTimeMillis() + secs * 1000L
            if (until > pauseUntil) pauseUntil = until
            if (botStreak >= 4) blocked = true
            Unit
        }
    }

    private fun waitIfPaused() {
        var now = System.currentTimeMillis()
        while (pauseUntil > now && !cancelled && !blocked) {
            JobState.message = "Pauză anti-blocare YouTube: " + ((pauseUntil - now) / 1000) + " s"
            JobState.changed()
            Thread.sleep(1000)
            now = System.currentTimeMillis()
        }
        if (baseMsg.isNotEmpty() && JobState.message.startsWith("Pauză")) JobState.message = baseMsg
    }

    // Încearcă mai multe variante, de la cea completă la cea mai simplă.
    // Varianta care funcționează se ține minte pentru melodiile următoare.
    private fun downloadOne(item: SongItem, dir: File, processId: String) {
        val start = level
        var lastError: Exception? = null
        var ok = false
        var attempt = start
        while (attempt < 4 && !ok) {
            try {
                if (attempt > start) {
                    dir.deleteRecursively()
                    dir.mkdirs()
                    item.state = SongItem.DOWNLOADING
                    item.percent = 0
                    push()
                }
                runDownload(item, dir, processId, attempt)
                ok = true
                if (attempt > level) level = attempt
            } catch (e: Exception) {
                if (cancelled) throw e
                lastError = e
                if (isBot(e.message ?: "")) {
                    botHit()
                    attempt = 4
                } else {
                    attempt++
                }
            }
        }
        if (!ok) throw (lastError ?: Exception("Descărcare eșuată"))
        val mp3 = dir.listFiles()?.firstOrNull { it.extension == "mp3" }
            ?: throw Exception("Nu s-a generat MP3")
        val saved = saveToMusic(mp3, item.title, item.playlist)
        item.uri = saved.uri.toString()
        getSharedPreferences("history", MODE_PRIVATE).edit()
            .putString("dl_" + item.id, saved.name).apply()
    }

    // lvl 0: complet (titlu, artist, copertă) | 1: fără copertă și titlu în fișier
    // lvl 2: opțiuni simple | 3: opțiuni simple cu alt client YouTube
    private fun runDownload(item: SongItem, dir: File, processId: String, lvl: Int) {
        val req = YoutubeDLRequest("https://www.youtube.com/watch?v=" + item.id)
        req.addOption("--no-playlist")
        if (lvl <= 1) {
            if (fastMode) {
                // Rapid: sursă mai mică și MP3 de 128 kbps
                req.addOption("-f", "bestaudio[abr<=130]/bestaudio/best")
                req.addOption("--audio-quality", "128K")
            } else {
                // Maxim: cel mai mare bitrate disponibil și MP3 de 320 kbps
                req.addOption("-f", "bestaudio/best")
                req.addOption("-S", "abr")
                req.addOption("--audio-quality", "320K")
            }
            req.addOption("--throttled-rate", "100K")
        } else {
            req.addOption("-f", "bestaudio/best")
            req.addOption("--audio-quality", if (fastMode) "5" else "0")
            if (lvl >= 3) req.addOption("--extractor-args", "youtube:player_client=android_vr")
        }
        req.addOption("-x")
        req.addOption("--audio-format", "mp3")
        if (lvl == 0) {
            req.addOption("--embed-metadata")
            if (!fastMode) {
                req.addOption("--embed-thumbnail")
                req.addOption("--convert-thumbnails", "jpg")
            }
        }
        req.addOption("-N", "4")
        req.addOption("--retries", "5")
        req.addOption("-o", dir.absolutePath + "/%(id)s.%(ext)s")

        var lastPush = -10
        YoutubeDL.getInstance().execute(req, processId) { p, _, line ->
            if (line.contains("[ExtractAudio]")) {
                if (item.state != SongItem.CONVERTING) {
                    item.state = SongItem.CONVERTING
                    push()
                }
            } else if (item.state == SongItem.DOWNLOADING) {
                val pct = p.toInt().coerceIn(0, 100)
                if (pct != item.percent) {
                    item.percent = pct
                    if (pct - lastPush >= 2 || pct >= 100) {
                        lastPush = pct
                        push()
                    }
                }
            }
        }
    }

    // True dacă melodia a mai fost descărcată și fișierul încă există în Music.
    private fun alreadyDownloaded(id: String): Boolean {
        val name = getSharedPreferences("history", MODE_PRIVATE).getString("dl_" + id, null)
            ?: return false
        return MediaUtil.find(this, name) != null
    }

    private fun saveToMusic(file: File, title: String, playlist: String): Saved {
        val clean = MediaUtil.cleanName(title).take(120).ifEmpty { "melodie" } + ".mp3"
        val values = ContentValues().apply {
            put(MediaStore.Audio.Media.DISPLAY_NAME, clean)
            put(MediaStore.Audio.Media.TITLE, title)
            put(MediaStore.Audio.Media.IS_MUSIC, 1)
            put(MediaStore.Audio.Media.MIME_TYPE, "audio/mpeg")
            put(MediaStore.Audio.Media.RELATIVE_PATH, MediaUtil.relativePath(playlist))
        }
        val uri = contentResolver.insert(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, values)
            ?: throw Exception("Nu pot crea fișierul în Music")
        contentResolver.openOutputStream(uri)!!.use { out ->
            file.inputStream().use { it.copyTo(out) }
        }
        return Saved(clean, uri)
    }
}
EOF_4_1
touch .part_4_ok

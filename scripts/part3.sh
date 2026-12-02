#!/bin/bash
set -e
mkdir -p "$(dirname "gradle.properties")"
cat > "gradle.properties" <<'EOF_3_1'
org.gradle.jvmargs=-Xmx2g
android.useAndroidX=true
kotlin.code.style=official
android.suppressUnsupportedCompileSdk=35
EOF_3_1
mkdir -p "$(dirname "app/build.gradle.kts")"
cat > "app/build.gradle.kts" <<'EOF_3_2'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

// Versiunea bibliotecii de descărcare. Workflow-ul o poate înlocui cu ultima versiune disponibilă.
val ytdlVersion: String = System.getenv("YTDL_VERSION") ?: "0.18.1"

android {
    namespace = "com.example.ytmp3"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.example.ytmp3"
        minSdk = 29
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
        ndk {
            abiFilters += listOf("arm64-v8a", "armeabi-v7a")
        }
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
        freeCompilerArgs += listOf("-Xskip-metadata-version-check")
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("io.github.junkfood02.youtubedl-android:library:$ytdlVersion")
    implementation("io.github.junkfood02.youtubedl-android:ffmpeg:$ytdlVersion")
}
EOF_3_2
mkdir -p "$(dirname "app/src/main/java/com/example/ytmp3/MainActivity.kt")"
cat > "app/src/main/java/com/example/ytmp3/MainActivity.kt" <<'EOF_3_3'
package com.example.ytmp3

import android.Manifest
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.content.res.ColorStateList
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.text.Editable
import android.text.TextWatcher
import android.util.LruCache
import android.view.HapticFeedbackConstants
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.widget.EditText
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.ScrollView
import android.widget.SeekBar
import android.widget.TextView
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import java.net.URL
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.Executors
import kotlin.math.abs

class MainActivity : AppCompatActivity() {

    private lateinit var scroll: ScrollView
    private lateinit var content: LinearLayout
    private lateinit var input: EditText
    private lateinit var clearBtn: View
    private lateinit var chipPlaylist: TextView
    private lateinit var chipSkip: TextView
    private lateinit var chipWorkers: TextView
    private lateinit var qMax: TextView
    private lateinit var qFast: TextView
    private lateinit var status: TextView
    private lateinit var emptyHint: TextView
    private lateinit var heroCard: View
    private lateinit var ring: RingProgressView
    private lateinit var thumb: ImageView
    private lateinit var heroPercent: TextView
    private lateinit var songTitle: TextView
    private lateinit var songCounter: TextView
    private lateinit var songFolder: TextView
    private lateinit var overallText: TextView
    private lateinit var progress: ProgressBar
    private lateinit var tabsBar: View
    private lateinit var tabViews: List<TextView>
    private lateinit var retryAll: TextView
    private lateinit var songList: LinearLayout
    private lateinit var mainBtn: TextView
    private lateinit var addBtn: View
    private lateinit var parallelPill: TextView
    private lateinit var playerCard: View
    private lateinit var playerThumb: ImageView
    private lateinit var playerTitle: TextView
    private lateinit var playerPlay: ImageView
    private lateinit var playerSeek: SeekBar
    private lateinit var playerCur: TextView
    private lateinit var playerTotal: TextView
    private lateinit var prefs: SharedPreferences

    @Volatile private var ready = false
    private var autoStart = false
    private var filter = 0
    private var playlistOn = false
    private var skipOn = true
    private var fastOn = false
    private var workers = 3

    // Player
    private var player: MediaPlayer? = null
    private var playingItem: SongItem? = null
    private var playerPrepared = false
    private var seeking = false
    private val uiHandler = Handler(Looper.getMainLooper())
    private val tick = object : Runnable {
        override fun run() {
            updateSeek()
            uiHandler.postDelayed(this, 500)
        }
    }

    private class Row(
        val item: SongItem,
        val root: View,
        val fg: View,
        val bar: ProgressBar,
        val pill: TextView,
        val retry: ImageView
    ) {
        var lastState = -1
        var lastPct = -1
        var lastPlaying = false
    }

    private val rows = ArrayList<Row>()
    private var renderedFor: List<SongItem>? = null
    private var bigShownId = ""
    private val cache = LruCache<String, Bitmap>(80)
    private val executor = Executors.newFixedThreadPool(2)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        scroll = findViewById(R.id.scroll)
        content = findViewById(R.id.content)
        input = findViewById(R.id.linkInput)
        clearBtn = findViewById(R.id.clearBtn)
        chipPlaylist = findViewById(R.id.chipPlaylist)
        chipSkip = findViewById(R.id.chipSkip)
        chipWorkers = findViewById(R.id.chipWorkers)
        qMax = findViewById(R.id.qMax)
        qFast = findViewById(R.id.qFast)
        status = findViewById(R.id.status)
        emptyHint = findViewById(R.id.emptyHint)
        heroCard = findViewById(R.id.heroCard)
        ring = findViewById(R.id.ring)
        thumb = findViewById(R.id.thumb)
        heroPercent = findViewById(R.id.heroPercent)
        songTitle = findViewById(R.id.songTitle)
        songCounter = findViewById(R.id.songCounter)
        songFolder = findViewById(R.id.songFolder)
        overallText = findViewById(R.id.overallPercent)
        progress = findViewById(R.id.progress)
        tabsBar = findViewById(R.id.tabsBar)
        retryAll = findViewById(R.id.retryAll)
        songList = findViewById(R.id.songList)
        mainBtn = findViewById(R.id.mainBtn)
        addBtn = findViewById(R.id.addBtn)
        parallelPill = findViewById(R.id.parallelPill)
        playerCard = findViewById(R.id.playerCard)
        playerThumb = findViewById(R.id.playerThumb)
        playerTitle = findViewById(R.id.playerTitle)
        playerPlay = findViewById(R.id.playerPlay)
        playerSeek = findViewById(R.id.playerSeek)
        playerCur = findViewById(R.id.playerCur)
        playerTotal = findViewById(R.id.playerTotal)
        tabViews = listOf(
            findViewById<TextView>(R.id.tabAll),
            findViewById<TextView>(R.id.tabActive),
            findViewById<TextView>(R.id.tabDone),
            findViewById<TextView>(R.id.tabErrors)
        )

        prefs = getSharedPreferences("settings", MODE_PRIVATE)
        playlistOn = prefs.getBoolean("playlist", false)
        skipOn = prefs.getBoolean("skip", true)
        fastOn = prefs.getBoolean("fast", false)
        workers = prefs.getInt("workers", 3).coerceIn(1, 4)
        applyChips()

        chipPlaylist.setOnClickListener {
            haptic(it)
            playlistOn = !playlistOn
            prefs.edit().putBoolean("playlist", playlistOn).apply()
            applyChips()
        }
        chipSkip.setOnClickListener {
            haptic(it)
            skipOn = !skipOn
            prefs.edit().putBoolean("skip", skipOn).apply()
            applyChips()
        }
        chipWorkers.setOnClickListener {
            haptic(it)
            workers = workers % 4 + 1
            prefs.edit().putInt("workers", workers).apply()
            applyChips()
        }
        qMax.setOnClickListener {
            haptic(it)
            fastOn = false
            prefs.edit().putBoolean("fast", false).apply()
            applyChips()
        }
        qFast.setOnClickListener {
            haptic(it)
            fastOn = true
            prefs.edit().putBoolean("fast", true).apply()
            applyChips()
        }

        for ((i, t) in tabViews.withIndex()) {
            t.setOnClickListener {
                haptic(it)
                filter = i
                render()
            }
        }

        input.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, st: Int, c: Int, a: Int) {}
            override fun onTextChanged(s: CharSequence?, st: Int, b: Int, c: Int) {}
            override fun afterTextChanged(s: Editable?) {
                clearBtn.visibility = if (s.isNullOrEmpty()) View.GONE else View.VISIBLE
            }
        })
        clearBtn.setOnClickListener {
            haptic(it)
            input.setText("")
        }
        findViewById<View>(R.id.pasteBtn).setOnClickListener {
            haptic(it)
            val cm = getSystemService(CLIPBOARD_SERVICE) as ClipboardManager
            val text = cm.primaryClip?.getItemAt(0)?.text?.toString()
            if (!text.isNullOrBlank()) {
                val cur = input.text.toString().trimEnd()
                input.setText(if (cur.isEmpty()) text.trim() else cur + "\n" + text.trim())
                input.setSelection(input.text.length)
            }
        }
        findViewById<View>(R.id.topBtn).setOnClickListener {
            haptic(it)
            scroll.smoothScrollTo(0, 0)
        }
        mainBtn.setOnClickListener {
            haptic(it)
            onMainClick()
        }
        addBtn.setOnClickListener {
            haptic(it)
            onAddClick()
        }
        retryAll.setOnClickListener {
            haptic(it)
            onRetry(JobState.items.filter { s -> s.state == SongItem.ERROR })
        }

        // Player
        playerPlay.setOnClickListener {
            haptic(it)
            togglePlay()
        }
        findViewById<View>(R.id.playerNext).setOnClickListener {
            haptic(it)
            playNeighbor(1)
        }
        findViewById<View>(R.id.playerPrev).setOnClickListener {
            haptic(it)
            playNeighbor(-1)
        }
        findViewById<View>(R.id.playerClose).setOnClickListener {
            haptic(it)
            closePlayer()
        }
        playerSeek.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(s: SeekBar?, p: Int, fromUser: Boolean) {
                if (fromUser) playerCur.text = fmt(p)
            }
            override fun onStartTrackingTouch(s: SeekBar?) {
                seeking = true
            }
            override fun onStopTrackingTouch(s: SeekBar?) {
                seeking = false
                val mp = player
                if (mp != null && playerPrepared) {
                    try {
                        mp.seekTo(s?.progress ?: 0)
                    } catch (e: IllegalStateException) {
                        // player eliberat
                    }
                }
            }
        })

        for (v in listOf(findViewById<View>(R.id.pasteBtn), findViewById<View>(R.id.topBtn),
            mainBtn, addBtn, chipPlaylist, chipSkip, chipWorkers, retryAll, playerPlay)) {
            pressable(v)
        }

        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
        }

        handleIntent(intent)

        Thread {
            try {
                YoutubeDL.getInstance().init(application)
                FFmpeg.getInstance().init(application)
                setStatus("Se actualizează yt-dlp...")
                val info = updateYtDlp()
                ready = true
                if (!JobState.running) setStatus("Gata. " + info + " Lipește un link.")
                if (autoStart) {
                    runOnUiThread {
                        autoStart = false
                        onMainClick()
                    }
                }
            } catch (e: Exception) {
                setStatus("Eroare inițializare: ${e.message}")
            }
        }.start()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent)
    }

    override fun onResume() {
        super.onResume()
        JobState.listener = { render() }
        render()
    }

    override fun onPause() {
        super.onPause()
        JobState.listener = null
    }

    override fun onDestroy() {
        super.onDestroy()
        releasePlayer()
        uiHandler.removeCallbacksAndMessages(null)
    }

    // Linkuri primite din „Distribuie” în aplicația YouTube.
    private fun handleIntent(i: Intent?) {
        if (i == null || i.action != Intent.ACTION_SEND) return
        val text = i.getStringExtra(Intent.EXTRA_TEXT) ?: return
        val urls = parseUrls(text)
        setIntent(Intent())
        if (urls.isEmpty()) return
        if (JobState.running) {
            submit(urls, false)
        } else {
            input.setText(urls.joinToString("\n"))
            if (ready) {
                onMainClick()
            } else {
                autoStart = true
                setStatus("Link primit. Pornesc imediat ce e gata...")
            }
        }
    }

    // Actualizează yt-dlp la ultima versiune stabilă și întoarce un text cu rezultatul.
    private fun updateYtDlp(): String {
        var result = "neactualizat"
        try {
            val yd = YoutubeDL.getInstance()
            val m = yd.javaClass.methods.first {
                it.name == "updateYoutubeDL" && it.parameterTypes.size == 2
            }
            val stable = findStable(m.parameterTypes[1])
            val res = m.invoke(yd, application, stable)
            result = if (res != null) res.toString().lowercase() else "ok"
        } catch (e: Throwable) {
            result = "actualizare eșuată"
        }
        var version = "?"
        try {
            val yd = YoutubeDL.getInstance()
            for (name in listOf("versionName", "version")) {
                val vm = yd.javaClass.methods.firstOrNull {
                    it.name == name && it.parameterTypes.size == 1
                } ?: continue
                val v = vm.invoke(yd, application)
                if (v != null && v.toString().isNotEmpty()) {
                    version = v.toString()
                    break
                }
            }
        } catch (e: Throwable) {
            // versiunea nu e disponibilă
        }
        return "yt-dlp " + version + " (" + result + ")."
    }

    // Găsește valoarea „STABLE” indiferent cum e definită în bibliotecă.
    private fun findStable(c: Class<*>): Any? {
        for (f in c.fields) {
            if (java.lang.reflect.Modifier.isStatic(f.modifiers) &&
                f.name.contains("STABLE", ignoreCase = true)
            ) {
                val v = f.get(null)
                if (v != null) return v
            }
        }
        for (n in c.declaredClasses) {
            if (n.simpleName.contains("STABLE", ignoreCase = true)) {
                try {
                    return n.getField("INSTANCE").get(null)
                } catch (e: Exception) {
                    // încercăm varianta următoare
                }
            }
        }
        try {
            val comp = c.getField("Companion").get(null)
            if (comp != null) {
                for (mm in comp.javaClass.methods) {
                    if (mm.parameterTypes.isEmpty() && mm.name.contains("STABLE", ignoreCase = true)) {
                        return mm.invoke(comp)
                    }
                }
            }
        } catch (e: Exception) {
            // încercăm varianta următoare
        }
        val consts = c.enumConstants
        if (consts != null) {
            for (x in consts) {
                if (x.toString().contains("STABLE", ignoreCase = true)) return x
            }
        }
        return null
    }

    private fun setStatus(msg: String) {
        JobState.message = msg
        runOnUiThread { status.text = msg }
    }

    private fun haptic(v: View) {
        v.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY)
    }

    // Efect de apăsare: butonul se micșorează puțin cât ții degetul pe el.
    private fun pressable(v: View) {
        v.setOnTouchListener { view, e ->
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN ->
                    view.animate().scaleX(0.94f).scaleY(0.94f).setDuration(80).start()
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL ->
                    view.animate().scaleX(1f).scaleY(1f).setDuration(120).start()
            }
            false
        }
    }

    private fun setChip(v: TextView, on: Boolean) {
        v.setBackgroundResource(if (on) R.drawable.bg_chip_on else R.drawable.bg_chip_off)
        v.setTextColor(getColor(if (on) R.color.cyan else R.color.text2))
        v.setCompoundDrawablesWithIntrinsicBounds(if (on) R.drawable.ic_check_small else 0, 0, 0, 0)
    }

    private fun applyChips() {
        setChip(chipPlaylist, playlistOn)
        setChip(chipSkip, skipOn)
        chipWorkers.text = "Simultan ×" + workers
        qMax.setBackgroundResource(if (!fastOn) R.drawable.bg_tab_on else 0)
        qMax.setTextColor(getColor(if (!fastOn) R.color.cyan else R.color.text2))
        qFast.setBackgroundResource(if (fastOn) R.drawable.bg_tab_on else 0)
        qFast.setTextColor(getColor(if (fastOn) R.color.cyan else R.color.text2))
    }

    private fun parseUrls(text: String): List<String> {
        return Regex("""https?://\S+""").findAll(text).map { it.value }.distinct().toList()
    }

    private fun onMainClick() {
        if (JobState.running) {
            startService(Intent(this, ConvertService::class.java).setAction(ConvertService.ACTION_STOP))
            return
        }
        val urls = parseUrls(input.text.toString())
        if (urls.isEmpty()) {
            setStatus("Nu am găsit niciun link (trebuie să înceapă cu http).")
            return
        }
        if (!ready) {
            setStatus("Încă se inițializează, mai așteaptă puțin.")
            return
        }
        submit(urls, false)
    }

    // Adaugă linkuri noi în coadă, fără să oprească conversia curentă.
    private fun onAddClick() {
        val urls = parseUrls(input.text.toString())
        if (urls.isEmpty()) {
            setStatus("Nu am găsit niciun link (trebuie să înceapă cu http).")
            return
        }
        submit(urls, false)
        input.setText("")
    }

    // Reîncearcă melodiile cu eroare (rândul vechi dispare, cel nou apare la final).
    private fun onRetry(list: List<SongItem>) {
        val toRetry = list.filter { it.tryChange(SongItem.ERROR, SongItem.REMOVED) }
        if (toRetry.isEmpty()) return
        val urls = toRetry.map { "https://www.youtube.com/watch?v=" + it.id }
        submit(urls, true)
    }

    private fun submit(urls: List<String>, retry: Boolean) {
        if (!JobState.running) {
            JobState.items = CopyOnWriteArrayList()
            JobState.current = -1
            JobState.message = "Se citește lista..."
            JobState.running = true
        } else {
            JobState.message = "Se adaugă în coadă..."
        }
        val i = Intent(this, ConvertService::class.java)
            .putStringArrayListExtra(ConvertService.EXTRA_URLS, ArrayList(urls))
            .putExtra(ConvertService.EXTRA_PLAYLIST, playlistOn)
            .putExtra(ConvertService.EXTRA_SKIP, skipOn)
            .putExtra(ConvertService.EXTRA_WORKERS, workers)
            .putExtra(ConvertService.EXTRA_RETRY, retry)
            .putExtra(ConvertService.EXTRA_FAST, fastOn)
        ContextCompat.startForegroundService(this, i)
        render()
    }

    private fun loadThumb(url: String, view: ImageView) {
        view.tag = url
        val cached = cache.get(url)
        if (cached != null) {
            view.scaleType = ImageView.ScaleType.CENTER_CROP
            view.setImageBitmap(cached)
            return
        }
        view.scaleType = ImageView.ScaleType.CENTER
        view.setImageResource(R.drawable.ic_play)
        executor.execute {
            try {
                val conn = URL(url).openConnection()
                conn.connectTimeout = 8000
                conn.readTimeout = 8000
                val bmp = conn.getInputStream().use { BitmapFactory.decodeStream(it) }
                if (bmp != null) {
                    cache.put(url, bmp)
                    runOnUiThread {
                        if (view.tag == url) {
                            view.scaleType = ImageView.ScaleType.CENTER_CROP
                            view.setImageBitmap(bmp)
                        }
                    }
                }
            } catch (e: Exception) {
                // fără miniatură, nu e grav
            }
        }
    }

    // ----- Player integrat -----

    private fun fmt(ms: Int): String {
        val s = ms / 1000
        return (s / 60).toString() + ":" + (s % 60).toString().padStart(2, '0')
    }

    private fun setContentBottom(dp: Int) {
        content.setPadding(
            content.paddingLeft, content.paddingTop, content.paddingRight,
            (dp * resources.displayMetrics.density).toInt()
        )
    }

    private fun resolveUri(item: SongItem): Uri? {
        val name = getSharedPreferences("history", MODE_PRIVATE).getString("dl_" + item.id, null)
            ?: return null
        return MediaUtil.find(this, name)
    }

    private fun playItem(item: SongItem) {
        val uriStr = item.uri ?: resolveUri(item)?.toString()
        if (uriStr == null) {
            setStatus("Nu găsesc fișierul pentru redare.")
            return
        }
        item.uri = uriStr
        if (playingItem === item && player != null) {
            togglePlay()
            return
        }
        releasePlayer()
        val mp = MediaPlayer()
        try {
            mp.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            mp.setDataSource(this, Uri.parse(uriStr))
            mp.setOnPreparedListener { p ->
                playerPrepared = true
                playerSeek.max = p.duration
                playerTotal.text = fmt(p.duration)
                p.start()
                updatePlayerUi()
            }
            mp.setOnCompletionListener { playNeighbor(1) }
            mp.setOnErrorListener { _, _, _ ->
                setStatus("Nu pot reda fișierul.")
                closePlayer()
                true
            }
            player = mp
            playingItem = item
            playerPrepared = false
            showPlayerCard(item)
            mp.prepareAsync()
        } catch (e: Exception) {
            mp.release()
            player = null
            playingItem = null
            setStatus("Nu pot reda fișierul.")
        }
    }

    private fun showPlayerCard(item: SongItem) {
        playerCard.visibility = View.VISIBLE
        playerTitle.text = item.title
        playerSeek.progress = 0
        playerCur.text = "0:00"
        playerTotal.text = "0:00"
        playerPlay.setImageResource(R.drawable.ic_play_big)
        loadThumb("https://i.ytimg.com/vi/" + item.id + "/default.jpg", playerThumb)
        setContentBottom(190)
        render()
    }

    private fun togglePlay() {
        val mp = player ?: return
        if (!playerPrepared) return
        try {
            if (mp.isPlaying) mp.pause() else mp.start()
        } catch (e: IllegalStateException) {
            // player eliberat
        }
        updatePlayerUi()
    }

    private fun updatePlayerUi() {
        val playing = try {
            player?.isPlaying == true
        } catch (e: IllegalStateException) {
            false
        }
        playerPlay.setImageResource(if (playing) R.drawable.ic_pause else R.drawable.ic_play_big)
        uiHandler.removeCallbacks(tick)
        if (player != null) uiHandler.post(tick)
    }

    private fun updateSeek() {
        val mp = player ?: return
        if (!playerPrepared || seeking) return
        try {
            val pos = mp.currentPosition
            playerSeek.progress = pos
            playerCur.text = fmt(pos)
        } catch (e: IllegalStateException) {
            // player eliberat
        }
    }

    // Trece la melodia următoare (1) sau anterioară (-1) dintre cele gata.
    private fun playNeighbor(dir: Int) {
        val items = JobState.items
        val cur = playingItem
        var idx = if (cur != null) items.indexOf(cur) else -1
        while (true) {
            idx += dir
            if (idx < 0 || idx >= items.size) break
            val s = items[idx]
            if (s.state == SongItem.DONE || s.state == SongItem.SKIPPED) {
                playItem(s)
                return
            }
        }
        if (dir > 0) {
            closePlayer()
        } else {
            try {
                player?.seekTo(0)
            } catch (e: IllegalStateException) {
                // player eliberat
            }
        }
    }

    private fun releasePlayer() {
        uiHandler.removeCallbacks(tick)
        try {
            player?.release()
        } catch (e: Exception) {
            // deja eliberat
        }
        player = null
        playerPrepared = false
    }

    private fun closePlayer() {
        releasePlayer()
        playingItem = null
        playerCard.visibility = View.GONE
        setContentBottom(104)
        render()
    }

    // ----- Lista de melodii -----

    // Tragi un rând în lateral ca să-l scoți din coadă (doar cât așteaptă).
    private inner class SwipeTouch(private val row: Row) : View.OnTouchListener {
        private var downX = 0f
        private var downY = 0f
        private var dragging = false
        private val slop = ViewConfiguration.get(this@MainActivity).scaledTouchSlop
        private val maxPx = 160f * resources.displayMetrics.density
        private val thresholdPx = 90f * resources.displayMetrics.density

        override fun onTouch(v: View, e: MotionEvent): Boolean {
            if (row.item.state != SongItem.WAITING && !dragging) return false
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    downX = e.rawX
                    downY = e.rawY
                    dragging = false
                    return true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = e.rawX - downX
                    val dy = e.rawY - downY
                    if (!dragging && abs(dx) > slop && abs(dx) > abs(dy)) {
                        dragging = true
                        v.parent?.requestDisallowInterceptTouchEvent(true)
                    }
                    if (dragging) v.translationX = dx.coerceIn(-maxPx, 0f)
                    return true
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    if (dragging) {
                        val dx = v.translationX
                        if (e.actionMasked == MotionEvent.ACTION_UP && dx <= -thresholdPx &&
                            row.item.tryChange(SongItem.WAITING, SongItem.REMOVED)
                        ) {
                            haptic(v)
                            row.root.animate().alpha(0f).setDuration(150)
                                .withEndAction { JobState.changed() }.start()
                        } else {
                            v.animate().translationX(0f).setDuration(150).start()
                        }
                    }
                    dragging = false
                    return true
                }
            }
            return false
        }
    }

    private fun addRow(item: SongItem) {
        val root = layoutInflater.inflate(R.layout.item_song, songList, false)
        val fg = root.findViewById<View>(R.id.rowFg)
        val thumbView = root.findViewById<ImageView>(R.id.rowThumb)
        val titleView = root.findViewById<TextView>(R.id.rowTitle)
        val bar = root.findViewById<ProgressBar>(R.id.rowBar)
        val pill = root.findViewById<TextView>(R.id.rowPill)
        val retry = root.findViewById<ImageView>(R.id.rowRetry)
        titleView.text = item.title
        loadThumb("https://i.ytimg.com/vi/" + item.id + "/default.jpg", thumbView)
        val row = Row(item, root, fg, bar, pill, retry)
        retry.setOnClickListener {
            haptic(it)
            onRetry(listOf(item))
        }
        fg.setOnTouchListener(SwipeTouch(row))
        // Atingi o melodie gata ca s-o redai în player.
        fg.setOnClickListener {
            val s = item.state
            if (s == SongItem.DONE || s == SongItem.SKIPPED) {
                haptic(it)
                playItem(item)
            } else if (s == SongItem.ERROR) {
                haptic(it)
                showError(item)
            }
        }
        root.alpha = 0f
        songList.addView(root)
        root.animate().alpha(1f).setDuration(200).start()
        rows.add(row)
    }

    // Arată motivul erorii pentru o melodie (se poate copia).
    private fun showError(item: SongItem) {
        val msg = if (item.errorMsg.isEmpty()) "Fără detalii." else item.errorMsg
        AlertDialog.Builder(this)
            .setTitle(item.title)
            .setMessage(msg)
            .setPositiveButton("Copiază") { _, _ ->
                val cm = getSystemService(CLIPBOARD_SERVICE) as ClipboardManager
                cm.setPrimaryClip(ClipData.newPlainText("eroare", msg))
            }
            .setNegativeButton("Închide", null)
            .show()
    }

    private fun matchesFilter(s: Int): Boolean {
        return when (filter) {
            0 -> s != SongItem.REMOVED
            1 -> s == SongItem.DOWNLOADING || s == SongItem.CONVERTING
            2 -> s == SongItem.DONE || s == SongItem.SKIPPED
            else -> s == SongItem.ERROR
        }
    }

    private fun stylePill(r: Row, s: Int, pct: Int) {
        var color = getColor(R.color.text2)
        var bg = R.drawable.bg_pill_wait
        var text = "AȘTEAPTĂ"
        var playable = false
        when (s) {
            SongItem.DOWNLOADING -> {
                text = pct.toString() + "%"
                bg = R.drawable.bg_pill_active
                color = getColor(R.color.cyan)
            }
            SongItem.CONVERTING -> {
                text = "CONVERSIE"
                bg = R.drawable.bg_pill_exists
                color = getColor(R.color.violet)
            }
            SongItem.DONE -> {
                text = "GATA"
                bg = R.drawable.bg_pill_wait
                color = getColor(R.color.text)
                playable = true
            }
            SongItem.ERROR -> {
                text = "EROARE"
                bg = R.drawable.bg_pill_error
                color = getColor(R.color.error)
            }
            SongItem.SKIPPED -> {
                text = "EXISTĂ"
                bg = R.drawable.bg_pill_exists
                color = getColor(R.color.violet)
                playable = true
            }
        }
        r.pill.text = text
        r.pill.setBackgroundResource(bg)
        r.pill.setTextColor(color)
        if (playable) {
            r.pill.setCompoundDrawablesWithIntrinsicBounds(R.drawable.ic_play_small, 0, 0, 0)
            r.pill.compoundDrawablePadding = (4 * resources.displayMetrics.density).toInt()
            r.pill.compoundDrawableTintList = ColorStateList.valueOf(color)
        } else {
            r.pill.setCompoundDrawablesWithIntrinsicBounds(0, 0, 0, 0)
        }
    }

    private fun render() {
        val items = JobState.items
        val running = JobState.running

        mainBtn.text = if (running) "STOP" else "CONVERT"
        mainBtn.setCompoundDrawablesWithIntrinsicBounds(
            if (running) R.drawable.ic_stop else R.drawable.ic_download, 0, 0, 0
        )
        addBtn.visibility = if (running) View.VISIBLE else View.INVISIBLE
        if (JobState.message.isNotEmpty()) status.text = JobState.message

        if (renderedFor !== items) {
            songList.removeAllViews()
            rows.clear()
            renderedFor = items
            bigShownId = ""
        }
        while (rows.size < items.size) addRow(items[rows.size])

        var nAll = 0
        var nActive = 0
        var nDone = 0
        var nErr = 0
        val count = minOf(items.size, rows.size)
        for (i in 0 until count) {
            val item = items[i]
            val row = rows[i]
            val s = item.state
            val pct = item.percent
            val isPlaying = playingItem === item
            if (s != SongItem.REMOVED) nAll++
            if (s == SongItem.DOWNLOADING || s == SongItem.CONVERTING) nActive++
            if (s == SongItem.DONE || s == SongItem.SKIPPED) nDone++
            if (s == SongItem.ERROR) nErr++

            if (s != row.lastState || isPlaying != row.lastPlaying) {
                row.fg.setBackgroundResource(
                    when {
                        isPlaying -> R.drawable.bg_row_playing
                        s == SongItem.DOWNLOADING || s == SongItem.CONVERTING -> R.drawable.bg_row_active
                        else -> R.drawable.bg_row
                    }
                )
                row.retry.visibility = if (s == SongItem.ERROR) View.VISIBLE else View.GONE
                row.lastPlaying = isPlaying
            }
            if (s != row.lastState || pct != row.lastPct) {
                stylePill(row, s, pct)
                val barValue = when (s) {
                    SongItem.DOWNLOADING -> pct
                    SongItem.CONVERTING, SongItem.DONE -> 100
                    else -> 0
                }
                row.bar.setProgress(barValue, true)
                row.lastState = s
                row.lastPct = pct
            }
            row.root.visibility = if (matchesFilter(s)) View.VISIBLE else View.GONE
        }

        val showHero = running || nAll > 0
        heroCard.visibility = if (showHero) View.VISIBLE else View.GONE
        tabsBar.visibility = if (showHero) View.VISIBLE else View.GONE
        emptyHint.visibility = if (showHero) View.GONE else View.VISIBLE
        retryAll.visibility = if (filter == 3 && nErr > 0) View.VISIBLE else View.GONE

        tabViews[0].text = "Toate " + nAll
        tabViews[1].text = "În curs " + nActive
        tabViews[2].text = "Gata " + nDone
        tabViews[3].text = "Erori " + nErr
        for ((i, t) in tabViews.withIndex()) {
            t.setBackgroundResource(if (i == filter) R.drawable.bg_tab_on else 0)
            t.setTextColor(getColor(if (i == filter) R.color.cyan else R.color.text2))
        }

        parallelPill.visibility = if (running && nActive > 0) View.VISIBLE else View.GONE
        parallelPill.text = nActive.toString() + " PARALEL"

        val cur = JobState.current
        if (cur in 0 until count) {
            val s = items[cur]
            val p = when (s.state) {
                SongItem.DOWNLOADING -> s.percent
                SongItem.CONVERTING, SongItem.DONE -> 100
                else -> 0
            }
            ring.setProgress(p)
            heroPercent.text = p.toString() + "%"
            songTitle.text = s.title
            songCounter.text = "MELODIA " + (cur + 1) + " / " + items.size
            songFolder.text = MediaUtil.relativePath(s.playlist)
            if (bigShownId != s.id) {
                bigShownId = s.id
                loadThumb("https://i.ytimg.com/vi/" + s.id + "/mqdefault.jpg", thumb)
            }
        } else if (running) {
            ring.setProgress(0)
            heroPercent.text = "0%"
            songTitle.text = "Se citește lista..."
            songCounter.text = ""
        }
        val total = JobState.overallPercent()
        progress.setProgress(total, true)
        overallText.text = total.toString() + "%"
    }
}
EOF_3_3
touch .part_3_ok

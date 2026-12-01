#!/bin/bash
set -e
mkdir -p "$(dirname "app/src/main/res/layout/activity_main.xml")"
cat > "app/src/main/res/layout/activity_main.xml" <<'EOF_2_1'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg">

    <ScrollView
        android:id="@+id/scroll"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="@color/bg"
        android:fillViewport="true">

        <LinearLayout
            android:id="@+id/content"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:paddingStart="16dp"
            android:paddingTop="16dp"
            android:paddingEnd="16dp"
            android:paddingBottom="104dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <ImageView
                    android:layout_width="38dp"
                    android:layout_height="38dp"
                    android:contentDescription="Logo"
                    android:src="@drawable/logo" />

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="10dp"
                    android:layout_weight="1"
                    android:fontFamily="sans-serif"
                    android:letterSpacing="-0.02"
                    android:singleLine="true"
                    android:text="TDG YT CONVERT"
                    android:textColor="@color/text"
                    android:textSize="15sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/parallelPill"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:background="@drawable/bg_pill_exists"
                    android:drawableStart="@drawable/ic_bolt"
                    android:drawablePadding="4dp"
                    android:gravity="center_vertical"
                    android:paddingStart="8dp"
                    android:paddingTop="4dp"
                    android:paddingEnd="10dp"
                    android:paddingBottom="4dp"
                    android:text="0 PARALEL"
                    android:textColor="@color/violet"
                    android:textSize="10sp"
                    android:textStyle="bold"
                    android:visibility="gone" />
            </LinearLayout>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="16dp"
                android:background="@drawable/bg_input_pill"
                android:gravity="center_vertical"
                android:minHeight="52dp"
                android:orientation="horizontal"
                android:paddingStart="14dp"
                android:paddingEnd="8dp">

                <ImageView
                    android:layout_width="18dp"
                    android:layout_height="18dp"
                    android:contentDescription="Link"
                    android:src="@drawable/ic_link" />

                <EditText
                    android:id="@+id/linkInput"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="8dp"
                    android:layout_weight="1"
                    android:background="@null"
                    android:hint="Lipește linkuri YouTube"
                    android:inputType="textMultiLine|textUri"
                    android:maxLines="3"
                    android:paddingTop="10dp"
                    android:paddingBottom="10dp"
                    android:textColor="@color/text"
                    android:textColorHint="@color/hint"
                    android:textSize="13sp" />

                <ImageView
                    android:id="@+id/clearBtn"
                    android:layout_width="32dp"
                    android:layout_height="32dp"
                    android:contentDescription="Șterge"
                    android:padding="7dp"
                    android:src="@drawable/ic_close"
                    android:visibility="gone" />

                <ImageView
                    android:id="@+id/pasteBtn"
                    android:layout_width="38dp"
                    android:layout_height="38dp"
                    android:background="@drawable/bg_circle_cyan"
                    android:contentDescription="Lipește"
                    android:padding="9dp"
                    android:src="@drawable/ic_clipboard" />
            </LinearLayout>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:orientation="horizontal">

                <TextView
                    android:id="@+id/chipPlaylist"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:background="@drawable/bg_chip_off"
                    android:drawablePadding="4dp"
                    android:gravity="center_vertical"
                    android:paddingStart="11dp"
                    android:paddingTop="6dp"
                    android:paddingEnd="11dp"
                    android:paddingBottom="6dp"
                    android:text="Playlist"
                    android:textColor="@color/text2"
                    android:textSize="12sp" />

                <TextView
                    android:id="@+id/chipSkip"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="6dp"
                    android:background="@drawable/bg_chip_off"
                    android:drawablePadding="4dp"
                    android:gravity="center_vertical"
                    android:paddingStart="11dp"
                    android:paddingTop="6dp"
                    android:paddingEnd="11dp"
                    android:paddingBottom="6dp"
                    android:text="Sari existente"
                    android:textColor="@color/text2"
                    android:textSize="12sp" />

                <TextView
                    android:id="@+id/chipWorkers"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="6dp"
                    android:background="@drawable/bg_chip_off"
                    android:gravity="center_vertical"
                    android:paddingStart="11dp"
                    android:paddingTop="6dp"
                    android:paddingEnd="11dp"
                    android:paddingBottom="6dp"
                    android:text="Simultan ×3"
                    android:textColor="@color/text2"
                    android:textSize="12sp" />
            </LinearLayout>

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="14dp"
                android:letterSpacing="0.1"
                android:text="CALITATE"
                android:textColor="@color/hint"
                android:textSize="10sp" />

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="5dp"
                android:background="@drawable/bg_segment"
                android:orientation="horizontal"
                android:padding="3dp">

                <TextView
                    android:id="@+id/qMax"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:gravity="center"
                    android:paddingTop="8dp"
                    android:paddingBottom="8dp"
                    android:text="Maximă · 320 kbps"
                    android:textColor="@color/cyan"
                    android:textSize="12sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/qFast"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:gravity="center"
                    android:paddingTop="8dp"
                    android:paddingBottom="8dp"
                    android:text="Rapidă · 128 kbps"
                    android:textColor="@color/text2"
                    android:textSize="12sp" />
            </LinearLayout>

            <TextView
                android:id="@+id/status"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:text="Se inițializează..."
                android:textColor="@color/text2"
                android:textSize="12sp" />

            <TextView
                android:id="@+id/emptyHint"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="24dp"
                android:background="@drawable/bg_hero"
                android:gravity="center"
                android:lineSpacingExtra="4dp"
                android:padding="24dp"
                android:text="Lipește unul sau mai multe linkuri și apasă CONVERT.\nPoți și să distribui linkul direct din aplicația YouTube."
                android:textColor="@color/text2"
                android:textSize="13sp" />

            <LinearLayout
                android:id="@+id/heroCard"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_hero"
                android:orientation="vertical"
                android:padding="14dp"
                android:visibility="gone">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <FrameLayout
                        android:layout_width="80dp"
                        android:layout_height="80dp">

                        <com.example.ytmp3.RingProgressView
                            android:id="@+id/ring"
                            android:layout_width="match_parent"
                            android:layout_height="match_parent" />

                        <ImageView
                            android:id="@+id/thumb"
                            android:layout_width="54dp"
                            android:layout_height="54dp"
                            android:layout_gravity="center"
                            android:background="@drawable/bg_thumb_circle"
                            android:clipToOutline="true"
                            android:contentDescription="Miniatură"
                            android:scaleType="center"
                            android:src="@drawable/ic_play" />
                    </FrameLayout>

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:id="@+id/heroPercent"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="0%"
                            android:textColor="@color/cyan"
                            android:textSize="24sp"
                            android:textStyle="bold" />

                        <TextView
                            android:id="@+id/songTitle"
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="4dp"
                            android:ellipsize="end"
                            android:maxLines="2"
                            android:text="Se pregătește..."
                            android:textColor="@color/text"
                            android:textSize="14sp"
                            android:textStyle="bold" />

                        <TextView
                            android:id="@+id/songCounter"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="2dp"
                            android:textColor="@color/text2"
                            android:textSize="10sp" />
                    </LinearLayout>
                </LinearLayout>

                <TextView
                    android:id="@+id/songFolder"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:background="@drawable/bg_folder"
                    android:drawableStart="@drawable/ic_folder"
                    android:drawablePadding="6dp"
                    android:ellipsize="middle"
                    android:gravity="center_vertical"
                    android:paddingStart="8dp"
                    android:paddingTop="6dp"
                    android:paddingEnd="8dp"
                    android:paddingBottom="6dp"
                    android:singleLine="true"
                    android:text="Music/TDGYTCONVERT"
                    android:textColor="@color/text2"
                    android:textSize="10sp" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:orientation="horizontal">

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:text="TOTAL"
                        android:textColor="@color/text2"
                        android:textSize="10sp" />

                    <TextView
                        android:id="@+id/overallPercent"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="0%"
                        android:textColor="@color/cyan"
                        android:textSize="10sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <ProgressBar
                    android:id="@+id/progress"
                    style="?android:attr/progressBarStyleHorizontal"
                    android:layout_width="match_parent"
                    android:layout_height="5dp"
                    android:layout_marginTop="4dp"
                    android:max="100"
                    android:progressDrawable="@drawable/progress_bar" />
            </LinearLayout>

            <LinearLayout
                android:id="@+id/tabsBar"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_segment"
                android:orientation="horizontal"
                android:padding="3dp"
                android:visibility="gone">

                <TextView
                    android:id="@+id/tabAll"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:gravity="center"
                    android:paddingTop="7dp"
                    android:paddingBottom="7dp"
                    android:text="Toate 0"
                    android:textColor="@color/cyan"
                    android:textSize="11sp" />

                <TextView
                    android:id="@+id/tabActive"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:gravity="center"
                    android:paddingTop="7dp"
                    android:paddingBottom="7dp"
                    android:text="În curs 0"
                    android:textColor="@color/text2"
                    android:textSize="11sp" />

                <TextView
                    android:id="@+id/tabDone"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:gravity="center"
                    android:paddingTop="7dp"
                    android:paddingBottom="7dp"
                    android:text="Gata 0"
                    android:textColor="@color/text2"
                    android:textSize="11sp" />

                <TextView
                    android:id="@+id/tabErrors"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:gravity="center"
                    android:paddingTop="7dp"
                    android:paddingBottom="7dp"
                    android:text="Erori 0"
                    android:textColor="@color/text2"
                    android:textSize="11sp" />
            </LinearLayout>

            <TextView
                android:id="@+id/retryAll"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:background="@drawable/bg_chip_on"
                android:gravity="center"
                android:paddingTop="9dp"
                android:paddingBottom="9dp"
                android:text="REÎNCEARCĂ TOATE ERORILE"
                android:textColor="@color/cyan"
                android:textSize="12sp"
                android:textStyle="bold"
                android:visibility="gone" />

            <LinearLayout
                android:id="@+id/songList"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:orientation="vertical" />
        </LinearLayout>
    </ScrollView>

    <LinearLayout
        android:id="@+id/playerCard"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="bottom"
        android:layout_marginStart="12dp"
        android:layout_marginEnd="12dp"
        android:layout_marginBottom="82dp"
        android:background="@drawable/bg_player"
        android:elevation="8dp"
        android:orientation="vertical"
        android:padding="10dp"
        android:visibility="gone">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:id="@+id/playerThumb"
                android:layout_width="44dp"
                android:layout_height="33dp"
                android:background="@drawable/bg_thumb"
                android:clipToOutline="true"
                android:contentDescription="Miniatură"
                android:scaleType="center"
                android:src="@drawable/ic_play" />

            <TextView
                android:id="@+id/playerTitle"
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="10dp"
                android:layout_weight="1"
                android:ellipsize="end"
                android:singleLine="true"
                android:textColor="@color/text"
                android:textSize="13sp"
                android:textStyle="bold" />

            <ImageView
                android:id="@+id/playerPrev"
                android:layout_width="36dp"
                android:layout_height="36dp"
                android:contentDescription="Anterioara"
                android:padding="8dp"
                android:src="@drawable/ic_skip_prev" />

            <ImageView
                android:id="@+id/playerPlay"
                android:layout_width="40dp"
                android:layout_height="40dp"
                android:background="@drawable/bg_circle_cyan"
                android:contentDescription="Redă sau pauză"
                android:padding="10dp"
                android:src="@drawable/ic_play_big" />

            <ImageView
                android:id="@+id/playerNext"
                android:layout_width="36dp"
                android:layout_height="36dp"
                android:contentDescription="Următoarea"
                android:padding="8dp"
                android:src="@drawable/ic_skip_next" />

            <ImageView
                android:id="@+id/playerClose"
                android:layout_width="32dp"
                android:layout_height="32dp"
                android:contentDescription="Închide playerul"
                android:padding="7dp"
                android:src="@drawable/ic_close" />
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="4dp"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <TextView
                android:id="@+id/playerCur"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="0:00"
                android:textColor="@color/text2"
                android:textSize="10sp" />

            <SeekBar
                android:id="@+id/playerSeek"
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:progressTint="@color/cyan"
                android:thumbTint="@color/cyan" />

            <TextView
                android:id="@+id/playerTotal"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="0:00"
                android:textColor="@color/text2"
                android:textSize="10sp" />
        </LinearLayout>
    </LinearLayout>

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="bottom"
        android:layout_marginStart="12dp"
        android:layout_marginEnd="12dp"
        android:layout_marginBottom="14dp"
        android:background="@drawable/bg_bar"
        android:elevation="6dp"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:padding="6dp">

        <ImageView
            android:id="@+id/topBtn"
            android:layout_width="44dp"
            android:layout_height="44dp"
            android:background="@drawable/bg_circle_outline"
            android:contentDescription="Sus"
            android:scaleType="center"
            android:src="@drawable/ic_arrow_up" />

        <TextView
            android:id="@+id/mainBtn"
            android:layout_width="0dp"
            android:layout_height="44dp"
            android:layout_marginStart="8dp"
            android:layout_marginEnd="8dp"
            android:layout_weight="1"
            android:background="@drawable/bg_pill_main"
            android:clickable="true"
            android:drawableStart="@drawable/ic_download"
            android:drawablePadding="8dp"
            android:focusable="true"
            android:gravity="center"
            android:letterSpacing="0.08"
            android:paddingStart="30dp"
            android:paddingEnd="30dp"
            android:text="CONVERT"
            android:textColor="@color/on_cyan"
            android:textSize="14sp"
            android:textStyle="bold" />

        <ImageView
            android:id="@+id/addBtn"
            android:layout_width="44dp"
            android:layout_height="44dp"
            android:background="@drawable/bg_circle_outline"
            android:contentDescription="Adaugă în coadă"
            android:scaleType="center"
            android:src="@drawable/ic_plus"
            android:visibility="invisible" />
    </LinearLayout>
</FrameLayout>
EOF_2_1
mkdir -p "$(dirname "app/src/main/res/drawable-nodpi/logo.webp")"
cat > logo.b64 <<'EOF_2_2'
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
zMKV+6/uSNzkuvE+tQAAAAA=
EOF_2_2
base64 -d logo.b64 > "app/src/main/res/drawable-nodpi/logo.webp"
rm logo.b64
mkdir -p "$(dirname "app/src/main/res/layout/item_song.xml")"
cat > "app/src/main/res/layout/item_song.xml" <<'EOF_2_3'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:layout_marginBottom="6dp"
    android:background="@drawable/bg_swipe">

    <ImageView
        android:layout_width="22dp"
        android:layout_height="22dp"
        android:layout_gravity="end|center_vertical"
        android:layout_marginEnd="22dp"
        android:contentDescription="Șterge din coadă"
        android:src="@drawable/ic_trash" />

    <LinearLayout
        android:id="@+id/rowFg"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="@drawable/bg_row"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:padding="8dp">

        <ImageView
            android:id="@+id/rowThumb"
            android:layout_width="48dp"
            android:layout_height="36dp"
            android:background="@drawable/bg_thumb"
            android:clipToOutline="true"
            android:contentDescription="Miniatură"
            android:scaleType="center"
            android:src="@drawable/ic_play" />

        <LinearLayout
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="10dp"
            android:layout_marginEnd="8dp"
            android:layout_weight="1"
            android:orientation="vertical">

            <TextView
                android:id="@+id/rowTitle"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:ellipsize="end"
                android:maxLines="2"
                android:textColor="@color/text"
                android:textSize="12sp" />

            <ProgressBar
                android:id="@+id/rowBar"
                style="?android:attr/progressBarStyleHorizontal"
                android:layout_width="match_parent"
                android:layout_height="3dp"
                android:layout_marginTop="6dp"
                android:max="100"
                android:progressDrawable="@drawable/progress_bar" />
        </LinearLayout>

        <TextView
            android:id="@+id/rowPill"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:background="@drawable/bg_pill_wait"
            android:gravity="center_vertical"
            android:paddingStart="8dp"
            android:paddingTop="3dp"
            android:paddingEnd="8dp"
            android:paddingBottom="3dp"
            android:text="AȘTEAPTĂ"
            android:textColor="@color/text2"
            android:textSize="10sp"
            android:textStyle="bold" />

        <ImageView
            android:id="@+id/rowRetry"
            android:layout_width="32dp"
            android:layout_height="32dp"
            android:contentDescription="Reîncearcă"
            android:padding="6dp"
            android:src="@drawable/ic_refresh"
            android:visibility="gone" />
    </LinearLayout>
</FrameLayout>
EOF_2_3
mkdir -p "$(dirname "app/src/main/java/com/example/ytmp3/JobState.kt")"
cat > "app/src/main/java/com/example/ytmp3/JobState.kt" <<'EOF_2_4'
package com.example.ytmp3

import android.os.Handler
import android.os.Looper
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.atomic.AtomicInteger

class SongItem(val id: String, val title: String, val playlist: String = "") {
    private val stateRef = AtomicInteger(WAITING)

    var state: Int
        get() = stateRef.get()
        set(v) { stateRef.set(v) }

    @Volatile var percent: Int = 0

    // Mesajul de eroare (afișat când atingi un rând cu EROARE).
    @Volatile var errorMsg: String = ""

    // Adresa fișierului salvat (folosită de player).
    @Volatile var uri: String? = null

    // Schimbă starea doar dacă este încă cea așteptată (evită conflicte între interfață și lucrători).
    fun tryChange(from: Int, to: Int): Boolean = stateRef.compareAndSet(from, to)

    companion object {
        const val WAITING = 0
        const val DOWNLOADING = 1
        const val CONVERTING = 2
        const val DONE = 3
        const val ERROR = 4
        const val SKIPPED = 5
        const val REMOVED = 6
    }
}

object JobState {
    @Volatile var items: CopyOnWriteArrayList<SongItem> = CopyOnWriteArrayList()
    @Volatile var running: Boolean = false
    @Volatile var current: Int = -1
    @Volatile var message: String = ""
    @Volatile var listener: (() -> Unit)? = null
    private val handler = Handler(Looper.getMainLooper())

    fun changed() {
        handler.post { listener?.invoke() }
    }

    fun overallPercent(): Int {
        val list = items
        var sum = 0.0
        var count = 0
        for (s in list) {
            if (s.state == SongItem.REMOVED) continue
            count++
            sum += when (s.state) {
                SongItem.DOWNLOADING -> s.percent * 0.9
                SongItem.CONVERTING -> 95.0
                SongItem.DONE, SongItem.ERROR, SongItem.SKIPPED -> 100.0
                else -> 0.0
            }
        }
        if (count == 0) return 0
        return (sum / count).toInt().coerceIn(0, 100)
    }
}
EOF_2_4
mkdir -p "$(dirname "app/src/main/java/com/example/ytmp3/MediaUtil.kt")"
cat > "app/src/main/java/com/example/ytmp3/MediaUtil.kt" <<'EOF_2_5'
package com.example.ytmp3

import android.content.ContentUris
import android.content.Context
import android.net.Uri
import android.os.Environment
import android.provider.MediaStore

object MediaUtil {
    const val ROOT = "TDGYTCONVERT"
    private const val OLD_ROOT = "YT2MP3"

    fun cleanName(s: String): String = s.replace(Regex("""[\\/:*?"<>|]"""), "_").trim()

    // Folderul unei melodii: TDGYTCONVERT sau TDGYTCONVERT/Numele playlistului.
    fun relativePath(playlist: String): String {
        val c = cleanName(playlist).take(80).trim().trim('.')
        val folder = if (c.isEmpty()) ROOT else ROOT + "/" + c
        return Environment.DIRECTORY_MUSIC + "/" + folder
    }

    // Caută fișierul în folderul nou și în cel vechi (versiunile anterioare).
    fun find(context: Context, name: String): Uri? {
        return try {
            context.contentResolver.query(
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                arrayOf(MediaStore.Audio.Media._ID),
                MediaStore.Audio.Media.DISPLAY_NAME + "=? AND (" +
                    MediaStore.Audio.Media.RELATIVE_PATH + " LIKE ? OR " +
                    MediaStore.Audio.Media.RELATIVE_PATH + " LIKE ?)",
                arrayOf(
                    name,
                    Environment.DIRECTORY_MUSIC + "/" + ROOT + "%",
                    Environment.DIRECTORY_MUSIC + "/" + OLD_ROOT + "%"
                ),
                null
            )?.use { c ->
                if (c.moveToFirst()) {
                    ContentUris.withAppendedId(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, c.getLong(0))
                } else {
                    null
                }
            }
        } catch (e: Exception) {
            null
        }
    }
}
EOF_2_5
mkdir -p "$(dirname "app/src/main/AndroidManifest.xml")"
cat > "app/src/main/AndroidManifest.xml" <<'EOF_2_6'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />

    <application
        android:allowBackup="true"
        android:extractNativeLibs="true"
        android:icon="@mipmap/ic_launcher"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:label="@string/app_name"
        android:theme="@style/Theme.App">

        <service
            android:name=".ConvertService"
            android:exported="false"
            android:foregroundServiceType="dataSync" />

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
            <intent-filter>
                <action android:name="android.intent.action.SEND" />
                <category android:name="android.intent.category.DEFAULT" />
                <data android:mimeType="text/plain" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF_2_6
mkdir -p "$(dirname "app/src/main/res/drawable/ic_clipboard.xml")"
cat > "app/src/main/res/drawable/ic_clipboard.xml" <<'EOF_2_7'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="20dp"
    android:height="20dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:pathData="M8 5H6a2 2 0 0 0 -2 2v12a2 2 0 0 0 2 2h12a2 2 0 0 0 2 -2V7a2 2 0 0 0 -2 -2h-2"
        android:strokeColor="#FFFFFF"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:strokeWidth="2" />
    <path
        android:fillColor="#00000000"
        android:pathData="M9 3h6v4H9z"
        android:strokeColor="#FFFFFF"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:strokeWidth="2" />
</vector>
EOF_2_7
mkdir -p "$(dirname "app/src/main/res/values/themes.xml")"
cat > "app/src/main/res/values/themes.xml" <<'EOF_2_8'
<resources>
    <style name="Theme.App" parent="Theme.AppCompat.NoActionBar">
        <item name="colorPrimary">@color/cyan</item>
        <item name="colorPrimaryDark">@color/bg</item>
        <item name="colorAccent">@color/cyan</item>
        <item name="colorControlActivated">@color/cyan</item>
        <item name="colorControlNormal">@color/hint</item>
        <item name="android:windowBackground">@color/bg</item>
        <item name="android:statusBarColor">@color/bg</item>
        <item name="android:navigationBarColor">@color/bg</item>
        <item name="android:textColor">@color/text</item>
        <item name="android:textColorHint">@color/hint</item>
    </style>
</resources>
EOF_2_8
mkdir -p "$(dirname "app/src/main/res/drawable/ic_link.xml")"
cat > "app/src/main/res/drawable/ic_link.xml" <<'EOF_2_9'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="18dp"
    android:height="18dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:pathData="M10 14a3.5 3.5 0 0 0 5 0l3 -3a3.5 3.5 0 0 0 -5 -5l-0.5 0.5 M14 10a3.5 3.5 0 0 0 -5 0l-3 3a3.5 3.5 0 0 0 5 5l0.5 -0.5"
        android:strokeColor="#717171"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:strokeWidth="2" />
</vector>
EOF_2_9
mkdir -p "$(dirname "app/src/main/res/drawable/ic_folder.xml")"
cat > "app/src/main/res/drawable/ic_folder.xml" <<'EOF_2_10'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="14dp"
    android:height="14dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:pathData="M3 7a2 2 0 0 1 2 -2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2H5a2 2 0 0 1 -2 -2z"
        android:strokeColor="#AAAAAA"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:strokeWidth="2" />
</vector>
EOF_2_10
mkdir -p "$(dirname "app/src/main/res/drawable/ic_download.xml")"
cat > "app/src/main/res/drawable/ic_download.xml" <<'EOF_2_11'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="18dp"
    android:height="18dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:pathData="M12 4V15 M7 10.5L12 15.5L17 10.5 M5 20H19"
        android:strokeColor="#FFFFFF"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:strokeWidth="2.4" />
</vector>
EOF_2_11
mkdir -p "$(dirname "app/src/main/res/drawable/ic_close.xml")"
cat > "app/src/main/res/drawable/ic_close.xml" <<'EOF_2_12'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="18dp"
    android:height="18dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:pathData="M6 6L18 18 M18 6L6 18"
        android:strokeColor="#AAAAAA"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:strokeWidth="2.2" />
</vector>
EOF_2_12
mkdir -p "$(dirname "app/src/main/res/drawable/ic_plus.xml")"
cat > "app/src/main/res/drawable/ic_plus.xml" <<'EOF_2_13'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="20dp"
    android:height="20dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:pathData="M12 5V19 M5 12H19"
        android:strokeColor="#FFFFFF"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:strokeWidth="2.4" />
</vector>
EOF_2_13
mkdir -p "$(dirname "settings.gradle.kts")"
cat > "settings.gradle.kts" <<'EOF_2_14'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        maven("https://jitpack.io")
    }
}
rootProject.name = "YT2MP3"
include(":app")
EOF_2_14
mkdir -p "$(dirname "app/src/main/res/drawable/ic_pause.xml")"
cat > "app/src/main/res/drawable/ic_pause.xml" <<'EOF_2_15'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="20dp"
    android:height="20dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M6 5H10V19H6Z M14 5H18V19H14Z" />
</vector>
EOF_2_15
mkdir -p "$(dirname "app/src/main/res/drawable/ic_skip_prev.xml")"
cat > "app/src/main/res/drawable/ic_skip_prev.xml" <<'EOF_2_16'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="20dp"
    android:height="20dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M6 6H8V18H6Z M20 6V18L9 12Z" />
</vector>
EOF_2_16
mkdir -p "$(dirname "app/src/main/res/drawable/ic_play_small.xml")"
cat > "app/src/main/res/drawable/ic_play_small.xml" <<'EOF_2_17'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="10dp"
    android:height="10dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M7 4L7 20L20 12Z" />
</vector>
EOF_2_17
mkdir -p "$(dirname "app/src/main/res/drawable/ic_stop.xml")"
cat > "app/src/main/res/drawable/ic_stop.xml" <<'EOF_2_18'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="16dp"
    android:height="16dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M6 6H18V18H6Z" />
</vector>
EOF_2_18
mkdir -p "$(dirname "app/src/main/res/drawable/bg_pill_active.xml")"
cat > "app/src/main/res/drawable/bg_pill_active.xml" <<'EOF_2_19'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@android:color/transparent" />
    <corners android:radius="10dp" />
    <stroke android:width="1dp" android:color="@color/cyan" />
</shape>
EOF_2_19
mkdir -p "$(dirname "app/src/main/res/drawable/bg_player.xml")"
cat > "app/src/main/res/drawable/bg_player.xml" <<'EOF_2_20'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/card" />
    <corners android:radius="20dp" />
    <stroke android:width="1dp" android:color="@color/stroke_input" />
</shape>
EOF_2_20
mkdir -p "$(dirname "app/src/main/res/drawable/bg_card.xml")"
cat > "app/src/main/res/drawable/bg_card.xml" <<'EOF_2_21'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/card" />
    <corners android:radius="16dp" />
    <stroke android:width="1dp" android:color="@color/stroke" />
</shape>
EOF_2_21
mkdir -p "$(dirname "app/src/main/res/drawable/bg_input_pill.xml")"
cat > "app/src/main/res/drawable/bg_input_pill.xml" <<'EOF_2_22'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/card" />
    <corners android:radius="24dp" />
    <stroke android:width="1dp" android:color="@color/stroke" />
</shape>
EOF_2_22
mkdir -p "$(dirname "app/src/main/res/drawable/bg_row_playing.xml")"
cat > "app/src/main/res/drawable/bg_row_playing.xml" <<'EOF_2_23'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/card" />
    <corners android:radius="14dp" />
    <stroke android:width="1dp" android:color="@color/violet" />
</shape>
EOF_2_23
mkdir -p "$(dirname "app/src/main/res/drawable/bg_row_active.xml")"
cat > "app/src/main/res/drawable/bg_row_active.xml" <<'EOF_2_24'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/card" />
    <corners android:radius="14dp" />
    <stroke android:width="1dp" android:color="@color/cyan" />
</shape>
EOF_2_24
mkdir -p "$(dirname "app/src/main/res/drawable/bg_circle_outline.xml")"
cat > "app/src/main/res/drawable/bg_circle_outline.xml" <<'EOF_2_25'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="@android:color/transparent" />
    <stroke android:width="1dp" android:color="@color/hint" />
</shape>
EOF_2_25
mkdir -p "$(dirname "app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml")"
cat > "app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml" <<'EOF_2_26'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/icon_bg" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF_2_26
mkdir -p "$(dirname "app/src/main/res/drawable/bg_pill_error.xml")"
cat > "app/src/main/res/drawable/bg_pill_error.xml" <<'EOF_2_27'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/amber_tint" />
    <corners android:radius="10dp" />
</shape>
EOF_2_27
mkdir -p "$(dirname "app/src/main/res/drawable/bg_pill_wait.xml")"
cat > "app/src/main/res/drawable/bg_pill_wait.xml" <<'EOF_2_28'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/gray_tint" />
    <corners android:radius="10dp" />
</shape>
EOF_2_28
mkdir -p "$(dirname "app/src/main/res/drawable/bg_tab_on.xml")"
cat > "app/src/main/res/drawable/bg_tab_on.xml" <<'EOF_2_29'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/cyan_tint" />
    <corners android:radius="9dp" />
</shape>
EOF_2_29
mkdir -p "$(dirname "app/src/main/res/drawable/bg_pill_main.xml")"
cat > "app/src/main/res/drawable/bg_pill_main.xml" <<'EOF_2_30'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="@color/cyan" />
    <corners android:radius="22dp" />
</shape>
EOF_2_30
mkdir -p "$(dirname "app/src/main/res/drawable/bg_thumb_circle.xml")"
cat > "app/src/main/res/drawable/bg_thumb_circle.xml" <<'EOF_2_31'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="@color/stroke" />
</shape>
EOF_2_31
mkdir -p "$(dirname "build.gradle.kts")"
cat > "build.gradle.kts" <<'EOF_2_32'
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
EOF_2_32
mkdir -p "$(dirname ".gitignore")"
cat > ".gitignore" <<'EOF_2_33'
.gradle/
build/
local.properties
.idea/
*.iml
EOF_2_33
touch .part_2_ok

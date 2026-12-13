package com.foryou.recorder

import android.annotation.SuppressLint
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioPlaybackCaptureConfiguration
import android.media.AudioRecord
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaCodecList
import android.media.MediaFormat
import android.media.MediaMuxer
import android.media.MediaRecorder
import android.media.projection.MediaProjection
import android.os.Build
import android.os.Bundle
import java.io.File
import kotlin.math.abs
import kotlin.math.max

class HasilMesin(val durasiMs: Long, val ukuranBytes: Long)

/**
 * Perekam layar: video H.264 dari VirtualDisplay dan audio AAC dari suara internal atau mikrofon,
 * digabung ke MP4. Satu jalur untuk ketiga sumber suara. Jeda membuang frame dan sampel suara,
 * lalu menggeser cap waktu supaya hasilnya tanpa celah.
 */
class MesinPerekam(
    private val proyeksi: MediaProjection,
    private val konfig: PerekamKonfig,
    private val berkas: File,
    private val saatGalat: (String) -> Unit,
) {
    private companion object {
        const val MIME_VIDEO = "video/avc"
        const val MIME_AUDIO = "audio/mp4a-latm"
        const val SAMPEL_PER_DETIK = 48_000
        const val BITRATE_AUDIO = 128_000
        const val TIMEOUT_US = 10_000L
    }

    /** True bila kualitas terpaksa diturunkan dari yang diminta karena batas encoder. */
    var kualitasDisesuaikan = false
        private set

    private val kunci = Object()
    private var muxer: MediaMuxer? = null
    private var trackVideo = -1
    private var trackAudio = -1
    private var trackTerdaftar = 0
    private var muxerJalan = false
    private var batalMulai = false

    private lateinit var encoderVideo: MediaCodec
    private var encoderAudio: MediaCodec? = null
    private var rekamAudio: AudioRecord? = null
    private var layar: VirtualDisplay? = null
    private var threadVideo: Thread? = null
    private var threadAudio: Thread? = null

    private val adaAudio = konfig.sumber != Sumber.TANPA_SUARA
    private val kanal = if (konfig.sumber == Sumber.INTERNAL) 2 else 1
    private val byteRate = SAMPEL_PER_DETIK * kanal * 2

    @Volatile private var berhenti = false
    @Volatile private var dijeda = false
    private var mulaiUs = 0L
    private var jedaMulaiUs = 0L
    @Volatile private var totalJedaUs = 0L
    @Volatile private var terimaSejakUs = 0L
    @Volatile private var tungguKeyFrame = false
    @Volatile private var jangkarAudioBaru = true
    @Volatile private var ptsVideoTerakhir = -1L
    @Volatile private var ptsAudioTerakhir = -1L

    private fun sekarangUs() = System.nanoTime() / 1000

    /** Lama rekaman tanpa waktu jeda, dalam milidetik. */
    fun durasiMs(): Long {
        val akhir = if (dijeda) jedaMulaiUs else sekarangUs()
        return max(0L, (akhir - mulaiUs - totalJedaUs) / 1000)
    }

    /** Bila gagal di tengah jalan, semua yang sudah dibuka dilepas dulu supaya encoder perangkat tidak bocor. */
    fun mulai() {
        try {
            berkas.parentFile?.mkdirs()
            muxer = MediaMuxer(berkas.absolutePath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
            val permukaan = siapkanVideo()
            if (adaAudio) siapkanAudio()

            mulaiUs = sekarangUs()
            layar = proyeksi.createVirtualDisplay(
                "ForYouRecorder", konfig.lebar, konfig.tinggi, konfig.dpi,
                DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR, permukaan, null, null,
            )
            threadVideo = Thread({ alirVideo() }, "perekam-video").also { it.start() }
            if (adaAudio) {
                rekamAudio!!.startRecording()
                threadAudio = Thread({ alirAudio() }, "perekam-audio").also { it.start() }
            }
        } catch (e: Exception) {
            batal()
            throw e
        }
    }

    fun jeda() {
        if (dijeda || berhenti) return
        jedaMulaiUs = sekarangUs()
        dijeda = true
    }

    fun lanjut() {
        if (!dijeda || berhenti) return
        val sekarang = sekarangUs()
        totalJedaUs += sekarang - jedaMulaiUs
        terimaSejakUs = sekarang
        tungguKeyFrame = true
        jangkarAudioBaru = true
        // Frame pertama setelah lanjut harus keyframe, karena frame sebelumnya dibuang.
        encoderVideo.setParameters(Bundle().apply { putInt(MediaCodec.PARAMETER_KEY_REQUEST_SYNC_FRAME, 0) })
        dijeda = false
    }

    /** Menghentikan rekaman, menutup berkas, dan mengembalikan durasi serta ukuran. */
    fun berhenti(): HasilMesin {
        if (dijeda) lanjut()
        val durasi = durasiMs()
        berhenti = true
        // Bila muxer belum sempat mulai, jangan biarkan thread menunggu selamanya.
        synchronized(kunci) { batalMulai = true; kunci.notifyAll() }
        runCatching { layar?.release() }
        runCatching { encoderVideo.signalEndOfInputStream() }
        threadVideo?.join(5_000)
        threadAudio?.join(5_000)
        val berhasil = muxerJalan && runCatching { muxer?.stop() }.isSuccess
        lepas()
        if (!berhasil) berkas.delete()
        return HasilMesin(if (berhasil) durasi else 0L, if (berhasil) berkas.length() else 0L)
    }

    /** Membatalkan tanpa menyimpan, dipakai saat gagal. */
    fun batal() {
        berhenti = true
        synchronized(kunci) { batalMulai = true; kunci.notifyAll() }
        runCatching { layar?.release() }
        threadVideo?.join(2_000)
        threadAudio?.join(2_000)
        lepas()
        berkas.delete()
    }

    private fun lepas() {
        runCatching { rekamAudio?.stop() }
        runCatching { rekamAudio?.release() }
        runCatching { encoderAudio?.stop() }
        runCatching { encoderAudio?.release() }
        if (::encoderVideo.isInitialized) {
            runCatching { encoderVideo.stop() }
            runCatching { encoderVideo.release() }
        }
        runCatching { muxer?.release() }
    }

    // ---- video ----

    private fun siapkanVideo(): android.view.Surface {
        var l = konfig.lebar
        var t = konfig.tinggi
        var fps = konfig.fps
        while (true) {
            val format = MediaFormat.createVideoFormat(MIME_VIDEO, l, t).apply {
                setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface)
                setInteger(MediaFormat.KEY_BIT_RATE, PerekamKonfig.bitrateUntuk(l, t, fps))
                setInteger(MediaFormat.KEY_FRAME_RATE, fps)
                setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 2)
            }
            val nama = MediaCodecList(MediaCodecList.REGULAR_CODECS).findEncoderForFormat(format)
            if (nama != null) {
                // Layar yang diam tetap menghasilkan frame (minimal 10 per detik) agar video tidak bercelah.
                format.setLong(MediaFormat.KEY_REPEAT_PREVIOUS_FRAME_AFTER, 100_000L)
                encoderVideo = MediaCodec.createByCodecName(nama)
                encoderVideo.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
                val permukaan = encoderVideo.createInputSurface()
                encoderVideo.start()
                return permukaan
            }
            kualitasDisesuaikan = true
            if (fps > 30) {
                fps = 30
            } else {
                l = PerekamKonfig.sejajar16(l * 0.75)
                t = PerekamKonfig.sejajar16(t * 0.75)
                check(l >= 320) { "Tidak ada encoder video yang cocok" }
            }
        }
    }

    private fun alirVideo() {
        val info = MediaCodec.BufferInfo()
        var deltaJam: Long? = null
        try {
            while (true) {
                val i = encoderVideo.dequeueOutputBuffer(info, TIMEOUT_US)
                if (i == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    trackVideo = daftarkanTrack(encoderVideo.outputFormat)
                    if (!tungguMuxer()) return
                    continue
                }
                if (i < 0) continue
                val buf = encoderVideo.getOutputBuffer(i)
                val dapatDitulis = info.size > 0 &&
                    info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG == 0 && muxerJalan
                if (dapatDitulis && buf != null) {
                    val sekarang = sekarangUs()
                    // Cap waktu permukaan umumnya satu jam dengan nanoTime; bila beda, geser.
                    val delta = deltaJam ?: if (abs(sekarang - info.presentationTimeUs) < 1_000_000) 0L
                    else sekarang - info.presentationTimeUs
                    deltaJam = delta
                    val mutlak = info.presentationTimeUs + delta
                    val keyFrame = info.flags and MediaCodec.BUFFER_FLAG_KEY_FRAME != 0
                    var tulis = !dijeda && mutlak >= terimaSejakUs
                    if (tulis && tungguKeyFrame) {
                        if (keyFrame) tungguKeyFrame = false else tulis = false
                    }
                    if (tulis) {
                        val pts = max(ptsVideoTerakhir + 1, mutlak - mulaiUs - totalJedaUs)
                        ptsVideoTerakhir = pts
                        info.presentationTimeUs = pts
                        buf.position(info.offset)
                        buf.limit(info.offset + info.size)
                        synchronized(kunci) { muxer!!.writeSampleData(trackVideo, buf, info) }
                    }
                }
                encoderVideo.releaseOutputBuffer(i, false)
                if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
            }
        } catch (e: Exception) {
            if (!berhenti) saatGalat("Video: ${e.message}")
        }
    }

    // ---- audio ----

    @SuppressLint("MissingPermission")
    private fun siapkanAudio() {
        val maskKanal = if (kanal == 2) AudioFormat.CHANNEL_IN_STEREO else AudioFormat.CHANNEL_IN_MONO
        val minBuf = AudioRecord.getMinBufferSize(SAMPEL_PER_DETIK, maskKanal, AudioFormat.ENCODING_PCM_16BIT)
        val ukuranBuf = max(minBuf * 2, 16_384)
        rekamAudio = if (konfig.sumber == Sumber.INTERNAL) {
            check(Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) { "Suara internal butuh Android 10" }
            val tangkap = AudioPlaybackCaptureConfiguration.Builder(proyeksi)
                .addMatchingUsage(AudioAttributes.USAGE_MEDIA)
                .addMatchingUsage(AudioAttributes.USAGE_GAME)
                .addMatchingUsage(AudioAttributes.USAGE_UNKNOWN)
                .build()
            AudioRecord.Builder()
                .setAudioPlaybackCaptureConfig(tangkap)
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(SAMPEL_PER_DETIK)
                        .setChannelMask(maskKanal)
                        .build(),
                )
                .setBufferSizeInBytes(ukuranBuf)
                .build()
        } else {
            AudioRecord(
                MediaRecorder.AudioSource.MIC, SAMPEL_PER_DETIK, maskKanal,
                AudioFormat.ENCODING_PCM_16BIT, ukuranBuf,
            )
        }
        check(rekamAudio!!.state == AudioRecord.STATE_INITIALIZED) { "Perekam suara gagal disiapkan" }

        val format = MediaFormat.createAudioFormat(MIME_AUDIO, SAMPEL_PER_DETIK, kanal).apply {
            setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
            setInteger(MediaFormat.KEY_BIT_RATE, BITRATE_AUDIO)
            setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 16_384)
        }
        encoderAudio = MediaCodec.createEncoderByType(MIME_AUDIO).also {
            it.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            it.start()
        }
    }

    private fun alirAudio() {
        val rec = rekamAudio!!
        val enc = encoderAudio!!
        val buffer = ByteArray(4096)
        var jangkarUs = 0L
        var byteSejakJangkar = 0L
        try {
            while (!berhenti) {
                val n = rec.read(buffer, 0, buffer.size)
                if (n < 0) { saatGalat("Audio: kode baca $n"); return }
                if (n == 0) continue
                if (dijeda) { jangkarAudioBaru = true; continue }
                val durasiPotongUs = n * 1_000_000L / byteRate
                if (jangkarAudioBaru) {
                    jangkarUs = max(ptsAudioTerakhir + 1, sekarangUs() - mulaiUs - totalJedaUs - durasiPotongUs)
                    byteSejakJangkar = 0
                    jangkarAudioBaru = false
                }
                var offset = 0
                while (offset < n) {
                    val idx = enc.dequeueInputBuffer(TIMEOUT_US)
                    if (idx < 0) { kosongkanAudio(enc); continue }
                    val ib = enc.getInputBuffer(idx)!!
                    ib.clear()
                    val len = minOf(ib.remaining(), n - offset)
                    ib.put(buffer, offset, len)
                    val pts = jangkarUs + (byteSejakJangkar + offset) * 1_000_000L / byteRate
                    enc.queueInputBuffer(idx, 0, len, pts, 0)
                    offset += len
                }
                byteSejakJangkar += n
                kosongkanAudio(enc)
            }
            akhiriAudio(enc)
        } catch (e: Exception) {
            if (!berhenti) saatGalat("Audio: ${e.message}")
        }
    }

    private fun akhiriAudio(enc: MediaCodec) {
        var terkirim = false
        while (!terkirim) {
            val idx = enc.dequeueInputBuffer(TIMEOUT_US)
            if (idx >= 0) {
                enc.queueInputBuffer(idx, 0, 0, max(0, ptsAudioTerakhir), MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                terkirim = true
            } else {
                kosongkanAudio(enc)
            }
        }
        // Tunggu EOS, paling lama sekitar 5 detik agar berhenti tidak menggantung.
        var percobaan = 0
        while (!kosongkanAudio(enc, tunggu = true) && ++percobaan < 500) { /* sampai EOS */ }
    }

    /** Mengambil keluaran encoder audio. Mengembalikan true bila sudah mencapai akhir aliran. */
    private fun kosongkanAudio(enc: MediaCodec, tunggu: Boolean = false): Boolean {
        val info = MediaCodec.BufferInfo()
        while (true) {
            val i = enc.dequeueOutputBuffer(info, if (tunggu) TIMEOUT_US else 0)
            when {
                i == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                    trackAudio = daftarkanTrack(enc.outputFormat)
                    if (!tungguMuxer()) return true
                }
                i >= 0 -> {
                    val buf = enc.getOutputBuffer(i)
                    if (buf != null && info.size > 0 && muxerJalan &&
                        info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG == 0
                    ) {
                        val pts = max(ptsAudioTerakhir + 1, info.presentationTimeUs)
                        ptsAudioTerakhir = pts
                        info.presentationTimeUs = pts
                        buf.position(info.offset)
                        buf.limit(info.offset + info.size)
                        synchronized(kunci) { muxer!!.writeSampleData(trackAudio, buf, info) }
                    }
                    enc.releaseOutputBuffer(i, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return true
                }
                else -> return false
            }
        }
    }

    // ---- muxer ----

    private fun daftarkanTrack(format: MediaFormat): Int = synchronized(kunci) {
        val indeks = muxer!!.addTrack(format)
        trackTerdaftar++
        if (trackTerdaftar == (if (adaAudio) 2 else 1)) {
            muxer!!.start()
            muxerJalan = true
            kunci.notifyAll()
        }
        indeks
    }

    /** Menunggu semua trek terdaftar. False bila rekaman dibatalkan sebelum muxer mulai. */
    private fun tungguMuxer(): Boolean = synchronized(kunci) {
        while (!muxerJalan && !batalMulai) kunci.wait(50)
        muxerJalan
    }
}

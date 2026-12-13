package com.foryou.recorder

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.media.projection.MediaProjectionConfig
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Jembatan tipis ke Flutter. Seluruh logika perekaman ada di LayananPerekam dan MesinPerekam.
 * Alur: siapkan (izin + persetujuan layar) lalu mulai (menjalankan layanan), supaya hitung mundur
 * bisa berada di antaranya.
 */
class MainActivity : FlutterActivity() {
    private companion object {
        const val KODE_IZIN = 41
        const val KODE_PROYEKSI = 42
    }

    private var jembatanRekaman: JembatanRekaman? = null
    private var hasilSiap: MethodChannel.Result? = null
    private var sumberSiap = Sumber.TANPA_SUARA
    private var kodeProyeksi: Int? = null
    private var dataProyeksi: Intent? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        jembatanRekaman = JembatanRekaman(this, messenger)
        JembatanAplikasi(this, messenger)
        MethodChannel(messenger, "foryou/perekam").setMethodCallHandler(::tangani)
        EventChannel(messenger, "foryou/perekam/acara").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                StatusPerekam.pendengar = { events.success(it) }
            }

            override fun onCancel(arguments: Any?) { StatusPerekam.pendengar = null }
        })
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        tanganiAksiNotifikasi(intent)
    }

    override fun onDestroy() {
        jembatanRekaman?.tutup()
        super.onDestroy()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        tanganiAksiNotifikasi(intent)
    }

    /** Tombol Berhenti di notifikasi membuka aplikasi, lalu menghentikan rekaman. */
    private fun tanganiAksiNotifikasi(intent: Intent?) {
        if (intent?.action != LayananPerekam.AKSI_BERHENTI) return
        intent.action = null
        // MainActivity dapat dibuka aplikasi lain. Hanya notifikasi kita yang membawa token proses ini.
        if (intent.getStringExtra(LayananPerekam.EXTRA_TOKEN) != StatusPerekam.tokenAksi) return
        startService(Intent(this, LayananPerekam::class.java).setAction(LayananPerekam.AKSI_BERHENTI))
    }

    private fun tangani(panggilan: MethodCall, hasil: MethodChannel.Result) {
        when (panggilan.method) {
            "siapkan" -> siapkan(panggilan.argument<String>("sumber") ?: Sumber.TANPA_SUARA, hasil)
            "mulai" -> mulai(
                panggilan.argument<String>("preset") ?: "standar",
                panggilan.argument<Map<String, String>>("teks"),
                hasil,
            )
            "jeda" -> { kirimAksi(LayananPerekam.AKSI_JEDA); hasil.success(null) }
            "lanjut" -> { kirimAksi(LayananPerekam.AKSI_LANJUT); hasil.success(null) }
            "berhenti" -> { kirimAksi(LayananPerekam.AKSI_BERHENTI); hasil.success(null) }
            "status" -> hasil.success(StatusPerekam.snapshot())
            "versiAndroid" -> hasil.success(Build.VERSION.SDK_INT)
            "kePutuskanLatarBelakang" -> { kelayarUtama(); hasil.success(null) }
            "hasilTertunda" -> hasil.success(StatusPerekam.hasilTertunda)
            "ruangKosong" -> {
                val dir = LayananPerekam.direktori(this).also { it.mkdirs() }
                hasil.success(dir.usableSpace)
            }
            else -> hasil.notImplemented()
        }
    }

    // Pindah ke layar utama. moveTaskToBack menampilkan daftar aplikasi terbaru di sebagian perangkat.
    private fun kelayarUtama() {
        startActivity(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    private fun kirimAksi(aksi: String) {
        startService(Intent(this, LayananPerekam::class.java).setAction(aksi))
    }

    private fun siapkan(sumber: String, hasil: MethodChannel.Result) {
        if (StatusPerekam.status != StatusPerekam.SIAP || StatusPerekam.menutup || hasilSiap != null) {
            hasil.success(mapOf("ok" to false, "kode" to "sudah_merekam")); return
        }
        if (sumber == Sumber.INTERNAL && Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            hasil.success(mapOf("ok" to false, "kode" to "android_di_bawah_10")); return
        }
        val dir = LayananPerekam.direktori(this).also { it.mkdirs() }
        if (dir.usableSpace < RUANG_MINIMAL_BYTES) {
            hasil.success(mapOf("ok" to false, "kode" to "ruang_kurang")); return
        }
        lupakanProyeksi()
        hasilSiap = hasil
        sumberSiap = sumber

        val perlu = mutableListOf<String>()
        if (Build.VERSION.SDK_INT >= 33) perlu += Manifest.permission.POST_NOTIFICATIONS
        // Suara internal juga butuh izin ini menurut API Android, tetapi mikrofon tidak dipakai (TB-10).
        if (sumber != Sumber.TANPA_SUARA) perlu += Manifest.permission.RECORD_AUDIO
        val kurang = perlu.filter { checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }
        if (kurang.isEmpty()) mintaProyeksi() else requestPermissions(kurang.toTypedArray(), KODE_IZIN)
    }

    @Deprecated("Deprecated in Java")
    override fun onRequestPermissionsResult(kode: Int, izin: Array<out String>, hasil: IntArray) {
        super.onRequestPermissionsResult(kode, izin, hasil)
        if (kode == JembatanRekaman.KODE_IZIN_GALERI) {
            jembatanRekaman?.hasilIzin(hasil.firstOrNull() == PackageManager.PERMISSION_GRANTED)
            return
        }
        if (kode != KODE_IZIN) return
        val ditolak = izin.filterIndexed { i, _ -> hasil.getOrNull(i) != PackageManager.PERMISSION_GRANTED }
        // Notifikasi yang ditolak tidak menghalangi perekaman (PRD F01), hanya diberi peringatan.
        // Hasil kosong (dialog dibatalkan) juga dianggap ditolak: periksa izin yang benar-benar diberikan.
        val audioDiberikan = checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        if (Manifest.permission.RECORD_AUDIO in ditolak || (sumberSiap != Sumber.TANPA_SUARA && !audioDiberikan)) {
            selesaiSiap(false, if (sumberSiap == Sumber.MIKROFON) "izin_mikrofon_ditolak" else "izin_audio_ditolak")
        } else {
            mintaProyeksi()
        }
    }

    private fun mintaProyeksi() {
        val manajer = getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
        // Android 14 ke atas menawarkan "Bagikan satu aplikasi". Perekam layar butuh seluruh layar.
        val intent = if (Build.VERSION.SDK_INT >= 34) {
            manajer.createScreenCaptureIntent(MediaProjectionConfig.createConfigForDefaultDisplay())
        } else {
            manajer.createScreenCaptureIntent()
        }
        @Suppress("DEPRECATION")
        startActivityForResult(intent, KODE_PROYEKSI)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(kode: Int, hasil: Int, data: Intent?) {
        super.onActivityResult(kode, hasil, data)
        if (kode != KODE_PROYEKSI) return
        if (hasil == RESULT_OK && data != null) {
            kodeProyeksi = hasil
            dataProyeksi = data
            selesaiSiap(true, null)
        } else {
            selesaiSiap(false, "izin_layar_ditolak")
        }
    }

    private fun selesaiSiap(ok: Boolean, kode: String?) {
        val r = hasilSiap ?: return
        hasilSiap = null
        val nm = getSystemService(NOTIFICATION_SERVICE) as android.app.NotificationManager
        r.success(mapOf("ok" to ok, "kode" to kode, "notifikasiAktif" to nm.areNotificationsEnabled()))
    }

    private fun mulai(preset: String, teks: Map<String, String>?, hasil: MethodChannel.Result) {
        val kode = kodeProyeksi
        val data = dataProyeksi
        if (kode == null || data == null) { hasil.success(false); return }
        // Persetujuan layar hanya berlaku sekali (Android 14), jadi langsung dilepas.
        lupakanProyeksi()
        val intent = Intent(this, LayananPerekam::class.java)
            .setAction(LayananPerekam.AKSI_MULAI)
            .putExtra(LayananPerekam.EXTRA_KODE, kode)
            .putExtra(LayananPerekam.EXTRA_DATA, data)
            .putExtra(LayananPerekam.EXTRA_SUMBER, sumberSiap)
            .putExtra(LayananPerekam.EXTRA_PRESET, preset)
            .putExtra(LayananPerekam.EXTRA_TEKS, TeksNotifikasi.dari { teks?.get(it) }.keBundle())
        try {
            startForegroundService(intent)
            hasil.success(true)
        } catch (e: Exception) {
            hasil.success(false)
        }
    }

    private fun lupakanProyeksi() {
        kodeProyeksi = null
        dataProyeksi = null
    }
}

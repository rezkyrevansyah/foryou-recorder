package com.foryou.recorder

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.hardware.display.DisplayManager
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.DisplayMetrics
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.Executors

/** Layanan latar depan jenis mediaProjection yang memegang sesi perekaman. */
class LayananPerekam : Service() {
    companion object {
        const val AKSI_MULAI = "com.foryou.recorder.MULAI"
        const val AKSI_JEDA = "com.foryou.recorder.JEDA"
        const val AKSI_LANJUT = "com.foryou.recorder.LANJUT"
        const val AKSI_BERHENTI = "com.foryou.recorder.BERHENTI"
        const val EXTRA_KODE = "kode"
        const val EXTRA_DATA = "data"
        const val EXTRA_SUMBER = "sumber"
        const val EXTRA_PRESET = "preset"
        const val EXTRA_TOKEN = "token"
        const val EXTRA_TEKS = "teks"

        private const val SALURAN = "perekaman"
        private const val ID_NOTIFIKASI = 1001
        private const val JEDA_TIK_MS = 1000L

        fun direktori(konteks: Context) = File(konteks.filesDir, "rekaman")
    }

    private val utama = Handler(Looper.getMainLooper())
    private val pekerja = Executors.newSingleThreadExecutor()
    private var proyeksi: MediaProjection? = null
    private var berkas: File? = null
    private var sumber = Sumber.TANPA_SUARA
    private var teks = TeksNotifikasi()
    private var kunciCpu: PowerManager.WakeLock? = null

    private val tik = object : Runnable {
        override fun run() {
            val mesin = StatusPerekam.mesin ?: return
            val dir = berkas?.parentFile
            if (dir != null && dir.usableSpace < RUANG_MINIMAL_BYTES) {
                berhenti("ruang_penuh")
                return
            }
            StatusPerekam.kirim(mapOf("tipe" to "tik", "durasiMs" to mesin.durasiMs()))
            utama.postDelayed(this, JEDA_TIK_MS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            AKSI_MULAI -> mulai(intent)
            AKSI_JEDA -> jeda()
            AKSI_LANJUT -> lanjut()
            AKSI_BERHENTI -> berhenti("pengguna")
        }
        // Aksi tanpa rekaman yang berjalan tidak boleh meninggalkan layanan kosong.
        if (intent?.action != AKSI_MULAI && StatusPerekam.mesin == null && !StatusPerekam.menutup) stopSelf()
        return START_NOT_STICKY
    }

    private fun mulai(intent: Intent) {
        // Layanan dimulai lewat startForegroundService, jadi startForeground wajib dipanggil lebih dulu
        // dalam keadaan apa pun. Bila rekaman lain berjalan atau sedang ditutup, layanan sudah di latar depan.
        if (StatusPerekam.mesin != null || StatusPerekam.menutup) return
        sumber = intent.getStringExtra(EXTRA_SUMBER) ?: Sumber.TANPA_SUARA
        teks = intent.getBundleExtra(EXTRA_TEKS)?.let { b -> TeksNotifikasi.dari { b.getString(it) } } ?: TeksNotifikasi()
        val preset = intent.getStringExtra(EXTRA_PRESET) ?: "standar"
        val kode = intent.getIntExtra(EXTRA_KODE, 0)
        @Suppress("DEPRECATION")
        val data: Intent? = intent.getParcelableExtra(EXTRA_DATA)

        // Android 14: layanan harus berstatus latar depan sebelum token proyeksi diambil.
        try {
            mulaiLatarDepan(buatNotifikasi(dijeda = false, durasiMs = 0))
        } catch (e: Exception) {
            gagalMulai(e.message ?: e.javaClass.simpleName)
            return
        }
        if (data == null) { gagalMulai("Izin layar tidak ditemukan"); return }
        try {
            val manajer = getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
            val proyeksiBaru = manajer.getMediaProjection(kode, data)
                ?: throw IllegalStateException("Proyeksi tidak tersedia")
            proyeksi = proyeksiBaru
            proyeksiBaru.registerCallback(object : MediaProjection.Callback() {
                override fun onStop() { utama.post { berhenti("proyeksi_berhenti") } }
            }, utama)

            val (lebar, tinggi, dpi) = ukuranLayar()
            val konfig = PerekamKonfig.dari(sumber, preset, lebar, tinggi, dpi)
            val file = File(direktori(this), namaBerkas())
            berkas = file
            StatusPerekam.berkasAktif = file
            BerkasRekaman(this).tulisMeta(file, sumber, preset)
            val mesin = MesinPerekam(proyeksiBaru, konfig, file) { pesan ->
                utama.post { gagalBerjalan(pesan) }
            }
            mesin.mulai()
            kunciCpu = (getSystemService(Context.POWER_SERVICE) as PowerManager)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "ForYouRecorder:rekam")
                .apply { acquire() } // ponytail: tanpa batas waktu karena durasi rekaman tidak dibatasi; dilepas di semua jalur akhir.
            StatusPerekam.mesin = mesin
            StatusPerekam.status = StatusPerekam.MEREKAM
            StatusPerekam.kirim(
                mapOf(
                    "tipe" to "status", "status" to StatusPerekam.MEREKAM,
                    "durasiMs" to 0L, "disesuaikan" to mesin.kualitasDisesuaikan,
                ),
            )
            utama.postDelayed(tik, JEDA_TIK_MS)
        } catch (e: Exception) {
            gagalMulai(e.message ?: e.javaClass.simpleName)
        }
    }

    private fun jeda() {
        val mesin = StatusPerekam.mesin ?: return
        mesin.jeda()
        StatusPerekam.status = StatusPerekam.DIJEDA
        perbaruiNotifikasi(dijeda = true, durasiMs = mesin.durasiMs())
        StatusPerekam.kirim(
            mapOf("tipe" to "status", "status" to StatusPerekam.DIJEDA, "durasiMs" to mesin.durasiMs()),
        )
    }

    private fun lanjut() {
        val mesin = StatusPerekam.mesin ?: return
        if (dir()?.usableSpace?.let { it < RUANG_MINIMAL_BYTES } == true) { berhenti("ruang_penuh"); return }
        mesin.lanjut()
        StatusPerekam.status = StatusPerekam.MEREKAM
        perbaruiNotifikasi(dijeda = false, durasiMs = mesin.durasiMs())
        StatusPerekam.kirim(
            mapOf("tipe" to "status", "status" to StatusPerekam.MEREKAM, "durasiMs" to mesin.durasiMs()),
        )
    }

    private fun berhenti(alasan: String) {
        val mesin = StatusPerekam.mesin ?: return
        val file = berkas ?: return
        // Ambil proyeksi sekarang. Rekaman berikutnya memakai bidang yang sama, dan pekerjaan di bawah
        // tidak boleh menyentuh proyeksi milik rekaman baru.
        val proyeksiLama = proyeksi
        proyeksi = null
        StatusPerekam.mesin = null
        StatusPerekam.menutup = true
        StatusPerekam.status = StatusPerekam.SIAP
        utama.removeCallbacks(tik)
        // Menutup berkas memakan waktu, jadi jangan di thread utama.
        pekerja.execute {
            val hasil = runCatching { mesin.berhenti() }.getOrNull()
            runCatching { proyeksiLama?.stop() }
            utama.post {
                lepasKunciCpu()
                StatusPerekam.berkasAktif = null
                StatusPerekam.menutup = false
                if (hasil == null || hasil.durasiMs < 1000) {
                    BerkasRekaman(this).hapusBerkas(file)
                    StatusPerekam.kirim(mapOf("tipe" to "terlalu_singkat"))
                } else {
                    val acara = mapOf(
                        "tipe" to "selesai", "id" to file.nameWithoutExtension, "alasan" to alasan,
                        "durasiMs" to hasil.durasiMs, "ukuranBytes" to hasil.ukuranBytes,
                        "sumber" to sumber,
                    )
                    StatusPerekam.hasilTertunda = acara
                    StatusPerekam.kirim(acara)
                }
                if (alasan == "ruang_penuh") umumkanRuangPenuh()
                selesaiLayanan()
            }
        }
    }

    /** Notifikasi biasa (bukan latar depan) agar pengguna tahu rekaman berhenti sendiri (PRD F03). */
    private fun umumkanRuangPenuh() {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val buka = PendingIntent.getActivity(
            this, 3, packageManager.getLaunchIntentForPackage(packageName),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        nm.notify(
            ID_NOTIFIKASI + 1,
            Notification.Builder(this, SALURAN)
                .setSmallIcon(R.drawable.ic_stat_rekam)
                .setContentTitle(teks.ruangPenuh)
                .setAutoCancel(true)
                .setContentIntent(buka)
                .build(),
        )
    }

    /** Galat di tengah rekaman: simpan apa yang sudah terekam, bukan membuang semuanya. */
    private fun gagalBerjalan(@Suppress("UNUSED_PARAMETER") pesan: String) = berhenti("galat")

    private fun gagalMulai(pesan: String) {
        // Mesin yang gagal mulai sudah melepas dirinya sendiri dan belum sempat dicatat di StatusPerekam.
        runCatching { StatusPerekam.mesin?.batal() }
        StatusPerekam.mesin = null
        StatusPerekam.status = StatusPerekam.SIAP
        lepasKunciCpu()
        runCatching { proyeksi?.stop() }
        proyeksi = null
        StatusPerekam.berkasAktif = null
        berkas?.let { BerkasRekaman(this).hapusBerkas(it) }
        StatusPerekam.kirim(mapOf("tipe" to "galat", "kode" to "gagal_mulai", "pesan" to pesan))
        selesaiLayanan()
    }

    private fun selesaiLayanan() {
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun lepasKunciCpu() {
        kunciCpu?.takeIf { it.isHeld }?.release()
        kunciCpu = null
    }

    override fun onDestroy() {
        utama.removeCallbacks(tik)
        lepasKunciCpu()
        pekerja.shutdown()
        super.onDestroy()
    }

    private fun dir() = berkas?.parentFile

    private fun namaBerkas(): String {
        val format = SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US)
        format.timeZone = TimeZone.getTimeZone("Asia/Jakarta") // WIB
        return "Rekaman_${format.format(Date())}.mp4"
    }

    private fun ukuranLayar(): Triple<Int, Int, Int> {
        val wm = getSystemService(Context.WINDOW_SERVICE) as android.view.WindowManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val batas = wm.maximumWindowMetrics.bounds
            return Triple(batas.width(), batas.height(), resources.displayMetrics.densityDpi)
        }
        val metrik = DisplayMetrics()
        @Suppress("DEPRECATION")
        wm.defaultDisplay.getRealMetrics(metrik)
        return Triple(metrik.widthPixels, metrik.heightPixels, metrik.densityDpi)
    }

    // ---- notifikasi ----

    private fun mulaiLatarDepan(notifikasi: Notification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            var jenis = ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
            // Jenis mikrofon wajib bila AudioRecord dipakai (tersedia sejak Android 11).
            if (sumber != Sumber.TANPA_SUARA && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                jenis = jenis or ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
            }
            startForeground(ID_NOTIFIKASI, notifikasi, jenis)
        } else {
            startForeground(ID_NOTIFIKASI, notifikasi)
        }
    }

    private fun perbaruiNotifikasi(dijeda: Boolean, durasiMs: Long) {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.notify(ID_NOTIFIKASI, buatNotifikasi(dijeda, durasiMs))
    }

    private fun buatNotifikasi(dijeda: Boolean, durasiMs: Long): Notification {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.createNotificationChannel(
            NotificationChannel(SALURAN, teks.saluran, NotificationManager.IMPORTANCE_LOW),
        )
        val bukaApp = PendingIntent.getActivity(
            this, 0, packageManager.getLaunchIntentForPackage(packageName),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        // Berhenti membuka aplikasi langsung ke pratinjau, jadi memakai Activity, bukan Service.
        val berhentiIntent = Intent(this, MainActivity::class.java)
            .setAction(AKSI_BERHENTI).putExtra(EXTRA_TOKEN, StatusPerekam.tokenAksi)
            .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        val aksiBerhenti = Notification.Action.Builder(
            null, teks.berhenti,
            PendingIntent.getActivity(this, 2, berhentiIntent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT),
        ).build()
        val aksiJeda = Notification.Action.Builder(
            null, if (dijeda) teks.lanjut else teks.jeda,
            PendingIntent.getService(
                this, 1,
                Intent(this, LayananPerekam::class.java).setAction(if (dijeda) AKSI_LANJUT else AKSI_JEDA),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            ),
        ).build()

        return Notification.Builder(this, SALURAN)
            .setSmallIcon(R.drawable.ic_stat_rekam)
            .setContentTitle(if (dijeda) teks.dijeda else teks.merekam)
            .setContentText(if (dijeda) formatDurasi(durasiMs) else null)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(bukaApp)
            .apply {
                if (!dijeda) {
                    setUsesChronometer(true)
                    setWhen(System.currentTimeMillis() - durasiMs)
                    setShowWhen(true)
                }
            }
            .addAction(aksiJeda)
            .addAction(aksiBerhenti)
            .build()
    }

    private fun formatDurasi(ms: Long): String {
        val detik = ms / 1000
        return "%02d:%02d".format(detik / 60, detik % 60)
    }
}

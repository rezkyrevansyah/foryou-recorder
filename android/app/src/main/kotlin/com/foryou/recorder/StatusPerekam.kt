package com.foryou.recorder

import android.os.Handler
import android.os.Looper

/**
 * Status perekaman yang dibagi antara layanan latar depan dan jembatan Flutter.
 * Keduanya berjalan di proses yang sama, jadi cukup satu objek.
 */
object StatusPerekam {
    const val SIAP = "siap"
    const val MEREKAM = "merekam"
    const val DIJEDA = "dijeda"

    /** Rahasia proses ini untuk tombol Berhenti di notifikasi, supaya aplikasi lain tidak dapat menghentikan rekaman. */
    val tokenAksi: String = java.util.UUID.randomUUID().toString()

    @Volatile var status: String = SIAP

    /** True selama berkas rekaman sebelumnya masih ditutup. Rekaman baru belum boleh dimulai. */
    @Volatile var menutup = false
    @Volatile var mesin: MesinPerekam? = null

    /** Berkas yang sedang direkam. Tidak boleh muncul di daftar rekaman. */
    @Volatile var berkasAktif: java.io.File? = null

    /** Hasil terakhir yang belum diambil Flutter, mis. rekaman dihentikan lewat notifikasi saat aplikasi tertutup. */
    @Volatile var hasilTertunda: Map<String, Any?>? = null

    @Volatile var pendengar: ((Map<String, Any?>) -> Unit)? = null

    private val utama = Handler(Looper.getMainLooper())

    fun kirim(acara: Map<String, Any?>) {
        utama.post {
            val p = pendengar ?: return@post
            p(acara)
            // Sudah sampai ke Flutter, jadi tidak perlu disimpan lagi.
            if (acara["tipe"] == "selesai") hasilTertunda = null
        }
    }

    fun snapshot(): Map<String, Any?> = mapOf(
        "status" to status,
        "durasiMs" to (mesin?.durasiMs() ?: 0L),
    )
}

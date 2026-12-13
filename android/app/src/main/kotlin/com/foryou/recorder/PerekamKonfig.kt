package com.foryou.recorder

import kotlin.math.max
import kotlin.math.min

object Sumber {
    const val INTERNAL = "suaraInternal"
    const val MIKROFON = "mikrofon"
    const val TANPA_SUARA = "tanpaSuara"
}

/** Ruang kosong minimal untuk mulai dan terus merekam (PRD: 200 MB). */
const val RUANG_MINIMAL_BYTES = 200L * 1024 * 1024

/** Pengaturan satu sesi rekaman, diturunkan dari preset kualitas dan ukuran layar. */
data class PerekamKonfig(
    val sumber: String,
    val lebar: Int,
    val tinggi: Int,
    val dpi: Int,
    val fps: Int,
) {
    val bitrate: Int get() = bitrateUntuk(lebar, tinggi, fps)

    companion object {
        /** Hemat 720p/30, Standar 1080p/30, Tinggi 1080p/60. Tidak pernah diperbesar melebihi layar. */
        fun dari(sumber: String, preset: String, lebarLayar: Int, tinggiLayar: Int, dpi: Int): PerekamKonfig {
            val (sisiPendek, fps) = when (preset) {
                "hemat" -> 720 to 30
                "tinggi" -> 1080 to 60
                else -> 1080 to 30
            }
            val skala = min(1.0, sisiPendek.toDouble() / min(lebarLayar, tinggiLayar))
            return PerekamKonfig(sumber, sejajar16(lebarLayar * skala), sejajar16(tinggiLayar * skala), dpi, fps)
        }

        // Encoder perangkat murah lebih andal pada kelipatan 16.
        fun sejajar16(nilai: Double): Int = max(16, (nilai / 16).toInt() * 16)

        // ponytail: 0,1 bit per piksel per frame cukup untuk layar ponsel; sesuaikan bila hasil kurang tajam.
        // Batas atas 12 Mbps menjaga preset Tinggi sekitar 90 MB per menit, sesuai keterangan di Pengaturan.
        fun bitrateUntuk(lebar: Int, tinggi: Int, fps: Int): Int =
            (lebar.toLong() * tinggi * fps / 10).coerceIn(1_500_000L, 12_000_000L).toInt()
    }
}

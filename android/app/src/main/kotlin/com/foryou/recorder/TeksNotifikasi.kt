package com.foryou.recorder

import android.os.Bundle

/**
 * Teks notifikasi perekaman. Dart mengirimnya saat perekaman dimulai sesuai bahasa pilihan di aplikasi,
 * jadi sisi native tidak menyimpan terjemahan. Bawaannya bahasa Indonesia bila Dart tidak mengirim apa pun.
 */
data class TeksNotifikasi(
    val saluran: String = "Perekaman layar",
    val merekam: String = "Sedang merekam",
    val dijeda: String = "Rekaman dijeda",
    val jeda: String = "Jeda",
    val lanjut: String = "Lanjut",
    val berhenti: String = "Berhenti",
    val ruangPenuh: String = "Rekaman dihentikan karena ruang penyimpanan hampir penuh.",
) {
    fun keBundle() = Bundle().apply {
        putString("saluran", saluran)
        putString("merekam", merekam)
        putString("dijeda", dijeda)
        putString("jeda", jeda)
        putString("lanjut", lanjut)
        putString("berhenti", berhenti)
        putString("ruangPenuh", ruangPenuh)
    }

    companion object {
        /** Kunci yang tidak ada memakai teks bawaan. */
        fun dari(baca: (String) -> String?): TeksNotifikasi {
            val b = TeksNotifikasi()
            return TeksNotifikasi(
                saluran = baca("saluran") ?: b.saluran,
                merekam = baca("merekam") ?: b.merekam,
                dijeda = baca("dijeda") ?: b.dijeda,
                jeda = baca("jeda") ?: b.jeda,
                lanjut = baca("lanjut") ?: b.lanjut,
                berhenti = baca("berhenti") ?: b.berhenti,
                ruangPenuh = baca("ruangPenuh") ?: b.ruangPenuh,
            )
        }
    }
}

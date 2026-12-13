package com.foryou.recorder

import android.Manifest
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Jembatan ke Flutter untuk daftar dan tindakan rekaman. Pekerjaan berkas berjalan di thread latar,
 * hasilnya dikirim kembali di thread utama.
 */
class JembatanRekaman(private val activity: MainActivity, messenger: BinaryMessenger) {
    companion object {
        const val KODE_IZIN_GALERI = 43
        private const val SALURAN = "foryou/rekaman"
    }

    private val berkas = BerkasRekaman(activity)
    private val pekerja = Executors.newSingleThreadExecutor()
    private var menungguIzin: (() -> Unit)? = null
    private var gagalIzin: (() -> Unit)? = null

    init {
        MethodChannel(messenger, SALURAN).setMethodCallHandler(::tangani)
    }

    private fun aktif(): File? = StatusPerekam.berkasAktif

    private fun tangani(panggilan: MethodCall, hasil: MethodChannel.Result) {
        val id = panggilan.argument<String>("id")
        when (panggilan.method) {
            "daftar" -> kerja(hasil) { berkas.daftar(aktif()) }
            "detail" -> kerja(hasil) { berkas.detail(id.orEmpty(), aktif()) }
            "gambarMini" -> kerja(hasil) { dapatkan(id).let(berkas::gambarMini) }
            "hapus" -> kerja(hasil) { berkas.hapusBerkas(dapatkan(id)) }
            "bagikan" -> bagikan(id, hasil)
            "simpanKeGaleri" -> simpan(id, hasil)
            else -> hasil.notImplemented()
        }
    }

    /** Berkas milik id. Rekaman yang sedang direkam dianggap tidak ada. */
    private fun dapatkan(id: String?): File {
        val f = berkas.cari(id.orEmpty()) ?: throw GalatBerkas("tidak_ditemukan")
        if (f == aktif()) throw GalatBerkas("tidak_ditemukan")
        return f
    }

    private fun periksaUtuh(f: File) {
        if (berkas.detail(f.nameWithoutExtension, aktif())?.get("rusak") == true) throw GalatBerkas("rusak")
    }

    private fun kerja(hasil: MethodChannel.Result, blok: () -> Any?) {
        pekerja.execute {
            val keluaran = runCatching(blok)
            activity.runOnUiThread {
                keluaran.fold(
                    // Unit (hasil fungsi tanpa nilai) tidak dapat dikirim lewat channel dan membuat aplikasi crash.
                    onSuccess = { hasil.success(if (it is Unit) null else it) },
                    onFailure = {
                        val kode = (it as? GalatBerkas)?.kode ?: "gagal"
                        hasil.error(kode, it.message, null)
                    },
                )
            }
        }
    }

    private fun simpan(id: String?, hasil: MethodChannel.Result) {
        val lakukan = {
            kerja(hasil) {
                // Rekaman rusak tidak boleh sampai ke galeri (TB-08). Pemeriksaan membuka berkas, jadi di thread kerja.
                val f = dapatkan(id)
                periksaUtuh(f)
                berkas.simpanKeGaleri(f)
                null
            }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ||
            activity.checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED
        ) {
            lakukan()
        } else {
            if (menungguIzin != null) { hasil.error("gagal", "Permintaan izin sedang berjalan", null); return }
            menungguIzin = lakukan
            gagalIzin = { hasil.error("gagal", "Izin penyimpanan ditolak", null) }
            activity.requestPermissions(arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), KODE_IZIN_GALERI)
        }
    }

    fun hasilIzin(diberikan: Boolean) {
        val lanjut = menungguIzin
        val tolak = gagalIzin
        menungguIzin = null
        gagalIzin = null
        if (diberikan) lanjut?.invoke() else tolak?.invoke()
    }

    private fun bagikan(id: String?, hasil: MethodChannel.Result) {
        // Pemeriksaan keutuhan membuka berkas, jadi dilakukan di thread kerja. Menu bagikan dibuka di thread utama.
        pekerja.execute {
            val f = runCatching { dapatkan(id).also { periksaUtuh(it) } }
            activity.runOnUiThread {
                f.fold(
                    onSuccess = { bukaMenuBagikan(it, hasil) },
                    onFailure = { hasil.error((it as? GalatBerkas)?.kode ?: "gagal", it.message, null) },
                )
            }
        }
    }

    private fun bukaMenuBagikan(f: File, hasil: MethodChannel.Result) {
        try {
            val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.berkas", f)
            val kirim = Intent(Intent.ACTION_SEND).apply {
                type = "video/mp4"
                putExtra(Intent.EXTRA_STREAM, uri)
                clipData = ClipData.newRawUri("", uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            activity.startActivity(Intent.createChooser(kirim, null))
            hasil.success(null)
        } catch (e: Exception) {
            hasil.error("gagal", e.message, null)
        }
    }

    fun tutup() = pekerja.shutdown()
}

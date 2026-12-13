package com.foryou.recorder

import android.content.ContentValues
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Matrix
import android.media.MediaMetadataRetriever
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import kotlin.math.max

class GalatBerkas(val kode: String, pesan: String? = null) : RuntimeException(pesan ?: kode)

/**
 * Seluruh akses ke rekaman di penyimpanan aplikasi: daftar, detail, gambar mini, hapus,
 * dan pemindahan ke galeri. Satu berkas MP4 ditemani satu berkas JSON berisi sumber suara dan preset.
 */
class BerkasRekaman(private val konteks: Context) {
    companion object {
        private val ID_SAH = Regex("^[A-Za-z0-9_]{1,64}$")
        private const val FOLDER_GALERI = "ForYou Recorder"
        private const val LEBAR_MINI = 104
        private const val TINGGI_MINI = 112
    }

    private val dir: File get() = LayananPerekam.direktori(konteks)

    private fun meta(berkas: File) = File(berkas.parentFile, berkas.nameWithoutExtension + ".json")

    /** Mencatat sumber suara dan preset untuk rekaman yang baru dimulai. */
    fun tulisMeta(berkas: File, sumber: String, preset: String) {
        runCatching {
            meta(berkas).writeText(JSONObject().put("sumber", sumber).put("preset", preset).toString())
        }
    }

    fun hapusBerkas(berkas: File) {
        berkas.delete()
        meta(berkas).delete()
    }

    /** Berkas milik id, atau null bila id tidak sah atau berkasnya tidak ada. Mencegah akses di luar folder rekaman. */
    fun cari(id: String): File? {
        if (!ID_SAH.matches(id)) return null
        return File(dir, "$id.mp4").takeIf { it.isFile }
    }

    /** Daftar rekaman, terbaru di atas. Berkas yang sedang direkam tidak ikut. */
    fun daftar(aktif: File?): List<Map<String, Any?>> {
        val semua = dir.listFiles { f -> f.isFile && f.extension == "mp4" && f != aktif }.orEmpty()
        // Berkas JSON yang berkas videonya sudah tidak ada tidak berguna lagi. Yang baru ditulis (rekaman
        // yang baru dimulai setelah daftar video diambil) dibiarkan, supaya tidak terhapus karena balapan.
        val batas = System.currentTimeMillis() - 60_000
        dir.listFiles { f ->
            f.extension == "json" && f.nameWithoutExtension != aktif?.nameWithoutExtension && f.lastModified() < batas
        }
            .orEmpty()
            .filter { j -> semua.none { it.nameWithoutExtension == j.nameWithoutExtension } }
            .forEach { it.delete() }
        return semua.sortedByDescending { it.name }.map(::deskripsi)
    }

    fun detail(id: String, aktif: File?): Map<String, Any?>? =
        cari(id)?.takeIf { it != aktif }?.let(::deskripsi)

    private fun deskripsi(berkas: File): Map<String, Any?> {
        val durasi = durasiAtauNull(berkas)
        val data = runCatching { JSONObject(meta(berkas).readText()) }.getOrNull()
        return mapOf(
            "id" to berkas.nameWithoutExtension,
            "nama" to berkas.name,
            "path" to berkas.absolutePath,
            "ukuranBytes" to berkas.length(),
            "diubahMs" to berkas.lastModified(),
            "durasiMs" to durasi,
            "rusak" to (durasi == null),
            "sumber" to data?.optString("sumber"),
            "preset" to data?.optString("preset"),
        )
    }

    /** Durasi bila berkas dapat diputar. Null bila rusak, misalnya rekaman terhenti sebelum selesai ditutup. */
    private fun durasiAtauNull(berkas: File): Long? {
        if (berkas.length() == 0L) return null
        val r = MediaMetadataRetriever()
        return try {
            r.setDataSource(berkas.absolutePath)
            val adaVideo = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_VIDEO) == "yes"
            val durasi = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull()
            if (adaVideo && durasi != null && durasi > 0) durasi else null
        } catch (_: Exception) {
            null
        } finally {
            runCatching { r.release() }
        }
    }

    /** Gambar mini JPEG berukuran 2x desain (52x56 dp), dipotong dari tengah. */
    fun gambarMini(berkas: File): ByteArray? {
        val r = MediaMetadataRetriever()
        return try {
            r.setDataSource(berkas.absolutePath)
            val durasiUs = (r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L) * 1000
            val frame = r.getFrameAtTime(minOf(1_000_000L, durasiUs / 2), MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
                ?: return null
            val hasil = potongTengah(frame)
            ByteArrayOutputStream().use { out ->
                hasil.compress(Bitmap.CompressFormat.JPEG, 80, out)
                out.toByteArray()
            }
        } catch (_: Exception) {
            null
        } finally {
            runCatching { r.release() }
        }
    }

    private fun potongTengah(sumber: Bitmap): Bitmap {
        val skala = max(LEBAR_MINI.toFloat() / sumber.width, TINGGI_MINI.toFloat() / sumber.height)
        val matriks = Matrix().apply { postScale(skala, skala) }
        val lebar = minOf(sumber.width, (LEBAR_MINI / skala).toInt())
        val tinggi = minOf(sumber.height, (TINGGI_MINI / skala).toInt())
        val x = (sumber.width - lebar) / 2
        val y = (sumber.height - tinggi) / 2
        return Bitmap.createBitmap(sumber, x, y, lebar, tinggi, matriks, true)
    }

    /**
     * Memindahkan rekaman ke Movies/ForYou Recorder. Berkas asli baru dihapus setelah salinan terbukti utuh,
     * jadi bila gagal rekaman tetap aman di aplikasi dan tidak ada sisa salinan di galeri.
     */
    fun simpanKeGaleri(berkas: File) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) salinKeMediaStore(berkas) else salinKeFolderPublik(berkas)
        hapusBerkas(berkas)
    }

    private fun salinKeMediaStore(berkas: File) {
        val resolver = konteks.contentResolver
        val nilai = ContentValues().apply {
            put(MediaStore.Video.Media.DISPLAY_NAME, berkas.name)
            put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
            put(MediaStore.Video.Media.RELATIVE_PATH, "${Environment.DIRECTORY_MOVIES}/$FOLDER_GALERI")
            put(MediaStore.Video.Media.IS_PENDING, 1)
        }
        val uri = resolver.insert(MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY), nilai)
            ?: throw GalatBerkas("gagal", "Galeri tidak dapat ditulisi")
        try {
            val keluar = resolver.openFileDescriptor(uri, "w") ?: throw IOException("Tidak dapat membuka tujuan")
            keluar.use { fd ->
                java.io.FileOutputStream(fd.fileDescriptor).use { out ->
                    berkas.inputStream().use { it.copyTo(out, 256 * 1024) }
                    // Pastikan data benar-benar tertulis sebelum berkas asli dihapus.
                    out.fd.sync()
                }
            }
            val ukuran = resolver.openFileDescriptor(uri, "r")?.use { it.statSize }
            if (ukuran != berkas.length()) throw IOException("Ukuran salinan berbeda")
            nilai.clear()
            nilai.put(MediaStore.Video.Media.IS_PENDING, 0)
            resolver.update(uri, nilai, null, null)
        } catch (e: Exception) {
            runCatching { resolver.delete(uri, null, null) }
            throw GalatBerkas("gagal", e.message)
        }
    }

    // Android 8 dan 9: tulis langsung ke folder Movies (butuh izin WRITE_EXTERNAL_STORAGE), lalu pindai.
    @Suppress("DEPRECATION")
    private fun salinKeFolderPublik(berkas: File) {
        val tujuanDir = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES), FOLDER_GALERI)
        if (!tujuanDir.isDirectory && !tujuanDir.mkdirs()) throw GalatBerkas("gagal", "Folder galeri tidak dapat dibuat")
        var tujuan = File(tujuanDir, berkas.name)
        var n = 1
        while (tujuan.exists()) tujuan = File(tujuanDir, "${berkas.nameWithoutExtension}_${n++}.mp4")
        try {
            berkas.copyTo(tujuan)
            if (tujuan.length() != berkas.length()) throw IOException("Ukuran salinan berbeda")
        } catch (e: Exception) {
            tujuan.delete()
            throw GalatBerkas("gagal", e.message)
        }
        MediaScannerConnection.scanFile(konteks, arrayOf(tujuan.absolutePath), arrayOf("video/mp4"), null)
    }
}

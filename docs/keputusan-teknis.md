# Keputusan Teknis

Catatan alasan pilihan teknis ForYou Recorder. Acuan produk ada di [prd.md](prd.md).

## Perekaman: kode native sendiri, tanpa plugin

Mesin perekam ditulis langsung dengan MediaProjection, MediaCodec (H.264 dan AAC), dan MediaMuxer
di Kotlin, dengan layanan latar depan bertipe `mediaProjection`. Alasannya:

- Plugin perekam layar yang ada tidak memberi kendali atas jeda dan lanjut dengan penanda waktu yang
  benar, atas perekaman suara internal (AudioPlaybackCapture), dan atas berhenti otomatis saat ruang
  hampir penuh dengan berkas yang tetap utuh.
- Kode native tipis dan terpisah dari antarmuka. Flutter hanya bicara lewat dua saluran:
  `foryou/perekam` (MethodChannel dan EventChannel) dan `foryou/rekaman` (daftar, detail, simpan,
  bagikan, hapus), ditambah `foryou/aplikasi` untuk nomor versi.
- Ukuran: tanpa pustaka tambahan di sisi native selain AndroidX bawaan Flutter.

## Pustaka Dart

| Paket | Fungsi | Alasan |
| --- | --- | --- |
| `video_player` | Putar rekaman di Pratinjau | Paket resmi Flutter, memakai ExoPlayer, hanya memutar berkas lokal. Menambah izin `ACCESS_NETWORK_STATE`, dibuang di manifes karena tidak dipakai. `WAKE_LOCK` yang ikut ditambahkan dipakai sendiri oleh layanan perekam (lihat Ketahanan). |
| `shared_preferences` | Mengingat kualitas, hitung mundur, dan sumber suara | Paket resmi, tanpa izin, data tetap di ponsel. Jauh lebih ringan daripada basis data. |
| `flutter_localizations` | Teks bawaan rangka Material (tooltip dan teks sistem) dalam bahasa Indonesia dan English | Bagian dari SDK Flutter. |
| `intl` | Pemformat pesan untuk terjemahan yang dihasilkan `flutter gen-l10n` | Sudah menjadi dependensi `flutter_localizations`, jadi tidak menambah ukuran APK, izin, atau kode yang mengumpulkan data. |

Tidak ada paket analitik, iklan, jaringan, atau pelaporan galat. Izin `INTERNET` tidak ada.

## Ukuran APK

- APK universal 45 MB, terlalu besar. Rilis dibangun per arsitektur: arm64 sekitar 16 MB, armeabi-v7a
  sekitar 14 MB, x86_64 sekitar 18 MB. Semuanya di bawah 25 MB.
- Font dan ikon dibundel dan dipangkas: Inter tiga bobot (subset Latin) sekitar 50 KB per bobot, dan Lucide hanya 22 glyph yang dipakai (sekitar 8 KB). Ikon Material tidak dibundel lagi (`uses-material-design: false`), sehingga APK arm64 turun menjadi sekitar 16,6 MB.

## Kualitas rekaman

- Hemat 720p 30 fps, Standar 1080p 30 fps, Tinggi 1080p 60 fps. Resolusi tidak pernah diperbesar
  melebihi layar dan dibulatkan ke kelipatan 16 agar encoder perangkat murah tetap andal.
- Bitrate = piksel x fps / 10, dibatasi 1,5 sampai 12 Mbps. Batas atas membuat preset Tinggi sekitar
  90 MB per menit, sesuai keterangan di Pengaturan. Layar yang diam menghasilkan berkas jauh lebih kecil
  karena encoder memakai bitrate variabel.

## Penyimpanan rekaman

- Rekaman aktif ditulis ke `files/rekaman/` milik aplikasi dengan berkas `.json` pendamping (sumber suara
  dan preset). Folder ini tidak dapat dibaca aplikasi lain.
- Simpan ke Galeri di Android 10 ke atas memakai MediaStore (`Movies/ForYou Recorder`) tanpa izin
  penyimpanan. Berkas asli dihapus hanya setelah ukuran salinan terverifikasi. Di Android 8 dan 9 dipakai
  izin `WRITE_EXTERNAL_STORAGE` terbatas `maxSdkVersion=28`.
- Berbagi memakai `FileProvider` dan menu bagikan sistem. Aplikasi tidak mengunggah apa pun.

## Tampilan tanpa gaya Material

Redesain 1.2 menggambar sendiri semua komponen (tombol, baris pilihan, sakelar, navigasi bawah, dialog, dan pemberitahuan singkat) dari `GestureDetector`, `Container`, dan teks. `MaterialApp` dan `Scaffold` tetap dipakai sebagai rangka karena menyediakan rute, navigasi, dan teks bawaan, dan tidak menambah ukuran. Alasan tidak memakai pustaka UI: tidak ada dependensi baru, tidak ada kode yang mengumpulkan data, dan ukuran APK malah turun.

- Font Inter (OFL) dan ikon Lucide (ISC) dibundel sebagai aset, tanpa `google_fonts` dan tanpa unduhan saat berjalan (TB-02). Berkas font sudah di-subset dengan `fonttools`: Inter diinstansiasi ke bobot 400, 500, dan 600 pada ukuran optis 14, dibatasi ke aksara Latin, dan Lucide dibatasi ke glyph di `lib/theme/app_ikon.dart`. Lisensi ada di `assets/fonts`. Menambah ikon berarti menambah glyph ke subset itu.
- Titik status berkedip dan penanda memuat berhenti bergerak saat pengguna mematikan animasi di sistem. Pemberitahuan singkat memakai `AnimationBehavior.preserve` supaya umurnya tidak ikut diperpendek.
- Ruang kosong dibaca lewat metode `ruangKosong` yang sudah ada di sisi native. Gagal membaca dianggap cukup, karena native tetap memeriksa batas 200 MB saat mulai.

## Bahasa tampilan

Terjemahan memakai `flutter gen-l10n` dengan dua berkas ARB di `lib/l10n` (`app_id.arb` sebagai templat dan `app_en.arb`). Kode hasil generate ikut di repositori supaya build tidak bergantung pada langkah tambahan. Pilihan bahasa disimpan di pengaturan yang sudah ada (bawaan Indonesia) dan tidak mengikuti bahasa sistem, sehingga pengguna lama tidak melihat perubahan.

Notifikasi perekaman dibuat di Kotlin. Supaya sisi native tetap tipis dan tanpa terjemahan sendiri, Dart mengirim teks notifikasi saat perekaman dimulai (`TeksNotifikasi`). Bila tidak ada teks yang dikirim, Kotlin memakai teks Indonesia bawaan.

## Pengaturan

Empat nilai disimpan: preset kualitas, hitung mundur, sumber suara terakhir, dan bahasa tampilan. Penulisan diantrekan satu
per satu karena tiap penulisan menyimpan seluruh pengaturan. Pilihan baru dipakai hanya bila berhasil
ditulis. Preset sesi yang sedang berjalan diambil saat Mulai Rekam, sehingga perubahan di tengah rekaman
baru berlaku untuk rekaman berikutnya.

## Ketahanan dan privasi di sisi mesin

- Cadangan cloud dimatikan (`allowBackup=false` dan aturan ekstraksi data yang mengecualikan semuanya),
  sehingga rekaman tidak ikut cadangan Google atau pindah perangkat tanpa tindakan pengguna (TB-01).
- Layanan perekam memegang `PARTIAL_WAKE_LOCK` hanya selama merekam dan melepasnya di setiap jalur akhir
  (berhenti, gagal mulai, layanan dibuang). Ini menjaga CPU tetap hidup saat layar dikunci. Izin `WAKE_LOCK`
  hanya izin normal, tidak berkaitan dengan jaringan.
- Bila mulai merekam gagal di tengah jalan, mesin melepas encoder, muxer, dan VirtualDisplay sendiri.
- Setelah Berhenti, berkas ditutup di thread pekerja. Selama itu rekaman baru ditolak (`menutup`), supaya
  penutupan rekaman lama tidak mengganggu rekaman baru.
- Tombol Berhenti di notifikasi membawa token acak per proses. Aplikasi lain tidak dapat menghentikan rekaman
  lewat intent ke aktivitas yang diekspor.
- Pemeriksaan keutuhan berkas (MediaMetadataRetriever) dan penyalinan ke galeri berjalan di thread pekerja.
  Salinan galeri di-`fsync` sebelum berkas asli dihapus.

## Batasan yang diketahui

- Orientasi: video mengikuti orientasi layar saat rekaman dimulai. Memutar ponsel di tengah rekaman tidak
  mengubah ukuran video (hasilnya tampil dengan bilah hitam). MediaMuxer tidak dapat mengganti resolusi di
  satu berkas, jadi mengikuti rotasi berarti memulai ulang encoder dan menyambung berkas. Ditunda.
- MP4 menulis indeks (moov) saat berhenti. Bila proses aplikasi dimatikan paksa saat merekam, berkas tidak
  dapat diputar dan muncul sebagai `Rusak` (PRD F03), hanya dapat dihapus.
- APK rilis ditandatangani dengan kunci rilis tersendiri yang disimpan di luar repositori. Sidik jari sertifikat ada di README.

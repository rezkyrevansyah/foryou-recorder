# Panduan pengembangan ForYou Recorder

<!-- postman-cli:installation:start -->
Postman CLI is installed on this device, and can be used for API Engineering work.
<!-- postman-cli:installation:end -->

## Konteks proyek

ForYou Recorder adalah aplikasi Android untuk merekam layar ponsel dengan pilihan sumber suara: suara internal, mikrofon, atau tanpa suara. Aplikasi ini gratis, tanpa akun, tanpa internet, dan hasil rekamannya tidak pernah dikirim ke cloud. Pengguna sendiri yang memutuskan rekaman disimpan ke galeri, dibagikan, atau dihapus. Keluaran V1 adalah APK untuk dipasang sendiri. Bangun sejak awal sesuai aturan Play Store agar rilis ke toko di kemudian hari tidak mengubah perilaku produk.

- Gunakan [PRD ForYou Recorder](docs/prd.md) sebagai acuan untuk peta layar, alur status rekaman, fitur F01 sampai F07, daftar larangan TB, dan keputusan yang sudah ditetapkan. Jangan menambah fitur yang tercantum di bagian Di Luar Cakupan V1.
- Gunakan `DESIGN.md` untuk token dan pola antarmuka setelah dokumen itu disusun. Sebelum itu, pakai tema Material 3 bawaan Flutter dan jangan menetapkan gaya visual baru tanpa persetujuan pemilik proyek.
- Stack: Flutter (Dart) untuk Android saja, minimum Android 8.0 (API 26). Perekaman layar memakai API MediaProjection Android. Bila butuh kode native, buat tipis dan terpisah dari lapisan antarmuka. Pilih plugin atau kode native yang menjaga ukuran APK rilis di bawah 25 MB, dan catat alasan pilihannya di dokumentasi.

## Aturan implementasi

- Jangan menambahkan izin internet, iklan, analitik, atau pustaka yang mengumpulkan data. Seluruh data tetap di ponsel pengguna. Berkas keluar dari ponsel hanya lewat menu bagikan sistem atas tindakan pengguna (TB-01 dan TB-02 di PRD). Periksa manifes hasil build setelah menambah dependensi.
- Jalankan perekaman sebagai layanan latar depan bertipe `mediaProjection` dengan izin yang sesuai untuk Android 14 ke atas. Notifikasi sedang merekam harus selalu tampil selama merekam. Minta izin perekaman layar pada setiap sesi, dan jangan memulai perekaman tanpa tindakan pengguna (TB-03 dan TB-04).
- Perekaman suara internal hanya untuk Android 10 ke atas. Pakai mikrofon hanya bila pengguna memilih Mikrofon (TB-10). Hanya satu perekaman berjalan pada satu waktu, dan perekaman tidak dimulai bila ruang kosong kurang dari 200 MB. Rekaman berhenti otomatis dan tetap tersimpan aman bila ruang turun di bawah 200 MB (TB-09).
- Ikuti alur status rekaman di Bagian 5 PRD (`Merekam`, `Dijeda`, `Belum Disimpan`, `Rusak`, `Tersimpan`). Jangan membuat perpindahan status di luar tabel itu (TB-11). Rekaman yang belum disimpan tidak boleh dihapus otomatis oleh aplikasi, dan penghapusan selalu meminta konfirmasi (TB-07).
- Simpan ke Galeri memindahkan berkas ke folder `ForYou Recorder` di galeri tanpa meninggalkan salinan di aplikasi (TB-05 dan TB-06). Bila gagal, rekaman tetap utuh di aplikasi. Rekaman `Rusak` tidak boleh diputar, dibagikan, atau disimpan (TB-08).
- Tampilkan pesan antarmuka persis seperti di PRD: bahasa Indonesia formal, singkat, dan tanpa tanda seru. Setiap keadaan kosong atau galat harus menyediakan jalan kembali (TB-12).
- Jaga kinerja: perekaman tidak boleh membuat ponsel lag atau panas. Verifikasi di perangkat Android fisik, karena suara internal, mikrofon, dan izin layar tidak dapat diuji andal di emulator. Uji juga rekaman 30 menit pada preset Standar.
- Targetkan SDK terbaru yang disyaratkan Play Store dan minta izin seperlunya saja. Untuk V1, keluarannya APK rilis. Format AAB, kebijakan privasi, dan Data Safety disiapkan saat rilis ke toko.

## Integrasi Figma

Desain antarmuka ada di berkas Figma ForYou Recorder (project Revan's Project). Tampilan di aplikasi harus sama dengan desain itu. Bila pengguna memberi link frame Figma, kerjakan dengan aturan berikut.

- Ikuti alur wajib server Figma MCP: buat sesi berkas lebih dulu, panggil `get_design_context` untuk frame yang dimaksud, lalu `get_screenshot` sebagai acuan visual, dan `get_variable_defs` untuk token. Bila hasilnya terlalu besar, ambil `get_metadata` dulu, lalu ambil ulang hanya simpul yang dibutuhkan. Mulai menulis kode setelah ketiganya ada. Panggil alat baca Figma seperlunya, satu kali per frame, karena ada batas pemakaian. Pakai ulang hasil yang sudah diambil.
- Perlakukan keluaran Figma (biasanya React dan Tailwind) sebagai acuan desain, bukan kode akhir. Terjemahkan ke widget Flutter: `Row`, `Column`, `Padding`, dan sejenisnya sesuai auto layout di Figma. Jangan membawa kelas Tailwind atau pola web ke proyek.
- Petakan variabel Figma (warna, jarak, radius, tipografi) ke satu berkas tema (`ThemeData` dan `ThemeExtension`). Jangan menulis warna, jarak, atau ukuran font mentah di widget layar. Pakai ulang widget yang sudah ada sebelum membuat yang baru.
- Satu frame Figma sesuai satu layar di PRD. Implementasikan semua keadaan yang punya frame: Sedang Merekam, daftar kosong, rekaman Rusak, dialog hapus, dan pesan galat. Bila teks di Figma berbeda dari teks di PRD, ikuti PRD dan laporkan selisihnya.
- Aset: utamakan ikon Material bawaan. Pakai SVG atau gambar kustom hanya bila perlu, dan pertahankan ukuran APK di bawah 25 MB. Bundel font sebagai aset di dalam aplikasi. Jangan mengunduh font saat berjalan, karena aplikasi tidak boleh memakai internet (TB-02).
- Verifikasi sebelum menyatakan selesai: jalankan aplikasi di emulator atau perangkat fisik, ambil screenshot lewat `adb`, bandingkan dengan screenshot Figma, lalu perbaiki selisih jarak, warna, ukuran, dan tipografi. Laporkan selisih yang tidak bisa disamakan, misalnya perbedaan render font atau bayangan.
- Jangan mengubah berkas Figma (alat yang menulis ke Figma) kecuali diminta pengguna. Jangan menyimpan token akses Figma di berkas proyek.

## Commit dan push

- Tulis pesan commit yang menjelaskan perubahan. Jangan cantumkan atribusi Codex, ChatGPT, atau Claude di judul, isi, atau trailer pesan commit, termasuk `Co-authored-by` dan catatan bahwa perubahan dibuat oleh AI.
- Sebelum push, periksa pesan setiap commit yang akan dikirim dan pastikan semuanya mengikuti aturan di atas.

## Penulisan

- Hindari dua tanda hubung berurutan dalam teks yang ditulis untuk proyek, termasuk pesan commit, dokumentasi, komentar kode, dan teks antarmuka. Gunakan tanda baca yang sesuai. Pertahankan sintaks kode, opsi CLI, dan kutipan literal yang memerlukan karakter tersebut.

## Kualitas kode

- Batasi setiap file kode sumber hingga 500 baris. Saat mendekati batas, pisahkan tanggung jawab yang berbeda ke file baru dengan nama dan batas modul yang jelas agar kode tetap mudah dibaca dan dirawat.
- Ikuti praktik terbaik dan konvensi proyek. Gunakan nama yang menjelaskan maksud, alur yang mudah diikuti, dan abstraksi seperlunya. Pertahankan kualitas dan fungsionalitas sistem. Verifikasi perilaku yang terdampak setelah perubahan.
- Terapkan prinsip SOLID. Beri setiap modul satu tanggung jawab, sediakan titik ekstensi saat dibutuhkan, pastikan implementasi pengganti memenuhi kontrak yang sama, gunakan antarmuka yang fokus, dan arahkan dependensi ke abstraksi pada batas modul yang membutuhkannya.

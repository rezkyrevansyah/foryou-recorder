# PRD · ForYou Recorder V1

Versi 1.0 · 13 Des 2026

## 1. Masalah

Pemilik ponsel Android yang ingin merekam layar sering menemui tiga hambatan. Perekam bawaan tidak selalu tersedia atau tidak memberi pilihan sumber suara yang jelas. Aplikasi perekam pihak ketiga umumnya berat, penuh iklan, meminta akun atau izin yang tidak perlu, dan sebagian mengunggah hasil rekaman ke penyimpanan daring. Akibatnya, pengguna sering mendapat rekaman tanpa suara (karena salah memilih sumber suara), ukuran aplikasi besar, dan rasa tidak aman terhadap data layar mereka sendiri.

## 2. Tujuan

ForYou Recorder adalah aplikasi Android sederhana untuk merekam layar ponsel dengan pilihan sumber suara (suara internal ponsel, mikrofon, atau tanpa suara), tanpa akun, tanpa internet, dan tanpa mengirim data ke mana pun. Hasil rekaman diputuskan sendiri oleh pengguna: disimpan ke galeri, dibagikan, atau dihapus.

- Pengguna dapat mulai merekam dengan cepat dan memilih sumber suara dengan jelas.
- Hasil rekaman berkualitas baik, dengan gambar dan suara selaras.
- Aplikasi ringan, tidak membebani ponsel saat merekam.
- Data pengguna tetap di perangkat; tidak ada akun, iklan, maupun pelacakan.

Ukuran keberhasilan V1:

- Ukuran berkas pemasangan (APK) di bawah 25 MB.
- Dari Beranda, rekaman dapat dimulai dengan paling banyak 2 ketukan (Mulai Rekam, lalu konfirmasi izin perekaman dari sistem). Izin yang hanya diminta pada pemakaian pertama tidak dihitung.
- Rekaman uji berdurasi 30 menit pada preset Standar selesai tanpa gagal, dan suara tidak terasa terlambat atau terputus saat diputar.
- Saat merekam, aplikasi lain (uji dengan satu permainan ringan selama 10 menit) tetap berjalan lancar tanpa penurunan yang terasa.

## 3. Pengguna dan Peran

| Peran | Tugas | Data yang dilihat | Ruang kerja | Perangkat utama |
| --- | --- | --- | --- | --- |
| Pengguna | Merekam layar, memilih sumber suara, meninjau, menyimpan ke galeri, membagikan, atau menghapus rekaman | Hanya rekaman dan pengaturan di ponselnya sendiri | Ruang Kerja Pengguna (seluruh layar aplikasi) | Ponsel Android 8.0 ke atas |

Aturan peran:

- Aplikasi hanya memiliki satu peran, yaitu Pengguna. Tidak ada akun, masuk, pendaftaran, maupun pembedaan hak akses.
- Seluruh data (rekaman belum tersimpan dan pengaturan) berada di ponsel Pengguna dan tidak dapat dilihat oleh pihak lain melalui aplikasi.
- Tidak ada pihak luar yang terlibat dalam aplikasi pada V1.

## 4. Arsitektur Ruang Kerja, Peta Rute, dan Navigasi

Aplikasi hanya memiliki satu ruang kerja dengan layar terdedikasi untuk setiap kebutuhan. Tidak ada area publik, area masuk, maupun rute layanan berkas.

```mermaid
flowchart LR
  beranda["/ (Beranda)"]

  subgraph kerja ["Ruang Kerja Pengguna"]
    hasil["/hasil — Hasil Rekaman"]
    pratinjau["/hasil/[id] — Pratinjau Rekaman"]
    atur["/pengaturan — Pengaturan"]
    tentang["/pengaturan/tentang — Tentang dan Catatan"]
    hilang["/tidak-ditemukan — Rekaman Tidak Ditemukan"]
  end

  beranda -->|"Berhenti merekam"| pratinjau
  beranda --> hasil
  beranda --> atur
  hasil --> pratinjau
  hasil -->|"ID tidak ada"| hilang
  pratinjau -->|"Simpan atau Hapus"| hasil
  atur --> tentang
  hilang -->|"Kembali"| hasil
```

### 4.1 Peta Rute Lengkap

| Area | Alamat Rute | Nama Layar | Peran Diizinkan | Fitur Terkait |
| --- | --- | --- | --- | --- |
| Ruang Kerja Pengguna | `/` | Beranda | Pengguna | F01, F02, F03 |
| Ruang Kerja Pengguna | `/hasil` | Hasil Rekaman | Pengguna | F04 |
| Ruang Kerja Pengguna | `/hasil/[id]` | Pratinjau Rekaman | Pengguna | F05 |
| Ruang Kerja Pengguna | `/pengaturan` | Pengaturan | Pengguna | F06 |
| Ruang Kerja Pengguna | `/pengaturan/tentang` | Tentang dan Catatan | Pengguna | F07 |
| Ruang Kerja Pengguna | `/tidak-ditemukan` | Rekaman Tidak Ditemukan | Pengguna | F05 |

### 4.2 Kerangka Tampilan (Shell) dan Navigasi

- **Ruang Kerja Pengguna** menggunakan kerangka ponsel dengan bilah navigasi bawah berisi tiga tujuan: **Beranda**, **Hasil Rekaman**, dan **Pengaturan**.
- Layar turunan (`/hasil/[id]`, `/pengaturan/tentang`, `/tidak-ditemukan`) menampilkan tombol kembali di bagian atas dan menyembunyikan bilah navigasi bawah.
- Pada layar Hasil Rekaman, jumlah rekaman yang belum disimpan ditampilkan sebagai angka kecil pada ikon navigasi bila ada.

### 4.3 Aturan Pengalihan dan Penjagaan Rute

- Tidak ada penjagaan masuk karena tidak ada akun.
- Membuka `/hasil/[id]` dengan ID yang tidak ada, atau rekamannya sudah disimpan ke galeri atau dihapus → dialihkan ke `/tidak-ditemukan`.
- Membuka `/hasil/[id]` untuk rekaman yang masih berstatus `Merekam` atau `Dijeda` → dialihkan ke `/`.
- Alamat rute yang tidak dikenal → dialihkan ke `/`.
- Saat perekaman sedang berjalan, membuka `/` menampilkan tampilan **Sedang Merekam**, bukan tombol Mulai Rekam.
- Berkas rekaman hanya dibuka oleh pemutar di dalam aplikasi atau dibagikan atas tindakan Pengguna; tidak ada alamat atau layanan yang dapat dipakai pihak lain untuk membaca berkas.

## 5. Alur Status

Rekaman punya 5 status: `Merekam`, `Dijeda`, `Belum Disimpan`, `Rusak`, dan `Tersimpan`. Status `Tersimpan` bersifat final: rekaman sudah berada di galeri dan tidak lagi tercatat di aplikasi.

| Dari | Ke | Pelaku | Tombol | Syarat |
| --- | --- | --- | --- | --- |
| (baru) | Merekam | Pengguna | Mulai Rekam | Izin perekaman layar diberikan; ruang penyimpanan kosong minimal 200 MB; hitung mundur selesai (bila diaktifkan); tidak ada rekaman lain yang berjalan |
| Merekam | Dijeda | Pengguna | Jeda | Tersedia di notifikasi dan di tampilan Sedang Merekam |
| Dijeda | Merekam | Pengguna | Lanjut | Ruang penyimpanan kosong minimal 200 MB |
| Merekam / Dijeda | Belum Disimpan | Pengguna | Berhenti | Durasi rekaman minimal 1 detik |
| Merekam | Belum Disimpan | Sistem | (otomatis) | Ruang penyimpanan kosong turun di bawah 200 MB |
| Merekam / Dijeda | (dibuang) | Pengguna | Berhenti | Durasi rekaman kurang dari 1 detik |
| Merekam / Dijeda | Rusak | Sistem | (otomatis) | Rekaman terhenti tak terduga dan berkasnya tidak dapat diputar saat aplikasi dibuka kembali |
| Merekam / Dijeda | Belum Disimpan | Sistem | (otomatis) | Rekaman terhenti tak terduga tetapi berkasnya masih dapat diputar saat aplikasi dibuka kembali |
| Belum Disimpan | Tersimpan | Pengguna | Simpan ke Galeri | Berkas utuh dan galeri dapat ditulisi |
| Belum Disimpan | (dihapus) | Pengguna | Hapus | Pengguna mengonfirmasi dialog hapus |
| Rusak | (dihapus) | Pengguna | Hapus | Pengguna mengonfirmasi dialog hapus |

Perpindahan di luar tabel ini tidak pernah terjadi. Durasi saat dijeda tidak dihitung ke dalam durasi rekaman.

## 6. Fitur

### Ruang Kerja Pengguna (seluruh layar aplikasi)

#### F01 · Mulai Merekam

- Rute: `/` (hanya Pengguna).
- Beranda menampilkan: penanda status satu baris (titik hijau berkedip dengan teks **Siap merekam**), pilihan sumber suara (F02), keterangan preset kualitas yang aktif (ketuk untuk menuju `/pengaturan`), dan tombol besar **Mulai Rekam**.
- Bila ruang penyimpanan kosong kurang dari 200 MB, penanda berubah menjadi titik kuning dengan teks **Ruang penyimpanan kurang** dan tombol **Mulai Rekam** nonaktif. Ruang dibaca saat aplikasi dibuka dan setiap kembali ke aplikasi.
- Pada pemakaian pertama, aplikasi meminta izin notifikasi. Bila ditolak, perekaman tetap dapat dilakukan, dengan peringatan: "Notifikasi tidak aktif. Untuk menghentikan rekaman, buka aplikasi ini."
- Ketuk **Mulai Rekam** memunculkan dialog izin perekaman layar dari sistem. Izin ini diminta pada setiap sesi rekaman. Bila ditolak, pengguna tetap di Beranda dengan pesan: "Izin perekaman layar diperlukan untuk mulai merekam."
- Bila ruang penyimpanan kosong kurang dari 200 MB, perekaman tidak dimulai dan tampil pesan: "Ruang penyimpanan tidak cukup untuk merekam."
- Bila hitung mundur aktif (bawaan), angka 3, 2, 1 tampil di Beranda. Setelah selesai, aplikasi otomatis berpindah ke latar belakang dan perekaman dimulai. Bila hitung mundur mati, perekaman langsung dimulai dengan perilaku perpindahan yang sama.
- Selama perekaman berjalan, Beranda menampilkan tampilan **Sedang Merekam**: pewaktu durasi, tombol **Jeda/Lanjut** dan **Berhenti**. Tombol Mulai Rekam tidak tersedia.
- Bila preset kualitas yang dipilih tidak didukung perangkat, aplikasi memakai kualitas tertinggi yang didukung dan menampilkan: "Kualitas disesuaikan dengan kemampuan perangkat."
- Layar boleh dikunci atau aplikasi ditutup dari daftar aplikasi terbaru tanpa menghentikan rekaman. Bila layar diputar, rekaman tetap utuh dan menyesuaikan orientasi.
- Pasca-aksi: Berhenti → membuka `/hasil/[id]` rekaman tersebut. Bila durasi kurang dari 1 detik, rekaman dibuang dan pengguna tetap di `/` dengan pesan: "Rekaman terlalu singkat dan tidak disimpan."
- Gagal memulai karena alasan lain: "Rekaman belum dapat dimulai. Silakan coba lagi."

#### F02 · Pilihan Sumber Suara

- Rute: `/` (bagian atas tombol Mulai Rekam).
- Tiga pilihan, hanya satu yang aktif: **Suara internal** (bawaan), **Mikrofon**, dan **Tanpa suara**. Pilihan terakhir diingat untuk sesi berikutnya.
- Di bawah pilihan Suara internal tampil catatan tetap: "Sebagian aplikasi memblokir perekaman suara internal."
- Pada Android di bawah 10, pilihan **Suara internal** nonaktif dengan keterangan: "Suara internal memerlukan Android 10 ke atas." Pilihan bawaan menjadi **Mikrofon**.
- Bila izin mikrofon diminta dan ditolak, tampil pesan: "Izin mikrofon diperlukan untuk merekam suara luar." beserta dua tombol: **Gunakan suara internal** dan **Tanpa suara**.
- Pilihan sumber suara tidak dapat diubah selama perekaman berjalan.
- Aplikasi tidak pernah memakai mikrofon bila pilihan aktif adalah Suara internal atau Tanpa suara.

#### F03 · Kontrol Rekaman lewat Notifikasi

- Rute: notifikasi sistem dan tampilan Sedang Merekam di `/`.
- Selama merekam, notifikasi tetap tampil dengan pewaktu durasi serta tombol **Jeda/Lanjut** dan **Berhenti**.
- **Berhenti** dari notifikasi membuka aplikasi langsung di `/hasil/[id]` rekaman tersebut.
- Bila ruang penyimpanan turun di bawah 200 MB, rekaman berhenti otomatis dan tersimpan aman sebagai `Belum Disimpan`. Notifikasi berubah menjadi: "Rekaman dihentikan karena ruang penyimpanan hampir penuh." Ketuk notifikasi membuka `/hasil/[id]`.
- Bila rekaman terhenti tak terduga (misalnya baterai habis), saat aplikasi dibuka kembali rekaman dipulihkan sebagai `Belum Disimpan` bila berkasnya masih dapat diputar, atau ditandai `Rusak` bila tidak.

#### F04 · Daftar Hasil Rekaman

- Rute: `/hasil`.
- Berisi rekaman berstatus `Belum Disimpan` dan `Rusak`. Urutan: terbaru di atas. Tanpa paginasi dan tanpa filter; daftar dimuat sekaligus dan digulir.
- Setiap item menampilkan gambar mini, nama berkas, tanggal-jam (contoh: `13 Des 2026, 14.30 WIB`), durasi (contoh: `01:25`), dan ukuran. Item `Rusak` diberi penanda teks **Rusak**.
- Selama ada item, tampil catatan di atas daftar: "Rekaman di sini belum ada di galeri dan akan hilang bila aplikasi dihapus atau datanya dibersihkan."
- Ketuk item → membuka `/hasil/[id]`.
- Keadaan kosong: "Belum ada rekaman. Mulai merekam dari Beranda." beserta tombol **Ke Beranda**.
- Gagal memuat: "Data rekaman belum dapat dimuat. Silakan coba lagi." beserta tombol **Coba Lagi**.

#### F05 · Pratinjau dan Tindak Lanjut Rekaman

- Rute: `/hasil/[id]` dan `/tidak-ditemukan`.
- Menampilkan pemutar video (putar/jeda, penggeser posisi) serta keterangan: nama berkas, tanggal-jam, durasi, ukuran, sumber suara, dan preset kualitas saat direkam.
- Empat tombol: **Simpan ke Galeri**, **Bagikan**, **Hapus**, dan tombol kembali.
- **Simpan ke Galeri** memindahkan rekaman ke folder `ForYou Recorder` di galeri. Pasca-aksi: dialihkan ke `/hasil` dengan notifikasi singkat "Rekaman disimpan ke galeri." Rekaman tidak lagi ada di aplikasi (tidak ada salinan ganda). Bila gagal: "Rekaman belum dapat disimpan ke galeri. Rekaman tetap aman di aplikasi." dan pengguna tetap di layar yang sama.
- **Bagikan** membuka menu bagikan bawaan Android. Aplikasi tidak mengunggah apa pun sendiri. Rekaman tetap berstatus `Belum Disimpan` setelah dibagikan.
- **Hapus** menampilkan dialog: "Hapus rekaman ini? Rekaman yang dihapus tidak dapat dikembalikan." dengan tombol **Batal** dan **Hapus**. Pasca-aksi (setelah **Hapus**): dialihkan ke `/hasil` dengan notifikasi singkat "Rekaman dihapus."
- Rekaman `Rusak`: tampil pesan "Rekaman ini tidak dapat diputar." dan hanya tombol **Hapus** yang tersedia (Putar, Simpan ke Galeri, dan Bagikan tidak tersedia).
- `/tidak-ditemukan` menampilkan "Rekaman tidak ditemukan. Mungkin sudah disimpan atau dihapus." beserta tombol **Kembali ke Hasil Rekaman**.

#### F06 · Pengaturan

- Rute: `/pengaturan`.
- **Kualitas rekaman**, satu pilihan dari tiga preset: **Hemat** (720p, 30 fps), **Standar** (1080p, 30 fps, bawaan), dan **Tinggi** (1080p, 60 fps). Setiap preset disertai keterangan singkat perkiraan ukuran berkas per menit.
- **Hitung mundur 3 detik** sebelum merekam: hidup (bawaan) atau mati.
- **Bahasa**, satu pilihan dari dua: **Bahasa Indonesia** (bawaan) dan **English**. Berlaku langsung di seluruh aplikasi, dan notifikasi perekaman berikutnya mengikuti pilihan ini.
- Perubahan tersimpan otomatis begitu dipilih dan berlaku untuk rekaman berikutnya. Perubahan saat rekaman berjalan berlaku mulai rekaman berikutnya.
- Tautan ke `/pengaturan/tentang`.
- Gagal menyimpan: "Pengaturan belum dapat disimpan. Silakan coba lagi."

#### F07 · Tentang dan Catatan

- Rute: `/pengaturan/tentang`.
- Memuat: nama dan nomor versi aplikasi, pernyataan "Aplikasi ini tidak memakai akun, tidak terhubung ke internet, dan tidak mengirim data apa pun.", serta catatan pemakaian:
  - Suara internal hanya dapat direkam di Android 10 ke atas dan dapat diblokir oleh sebagian aplikasi.
  - Suara internal dapat tidak terekam bila memakai headset Bluetooth tertentu.
  - Konten yang dilindungi aplikasi lain (misalnya layar perbankan atau layanan tontonan berbayar) dapat terekam sebagai layar hitam.
  - Rekaman yang belum disimpan ke galeri ikut hilang bila aplikasi dihapus.

## 7. Aturan yang Berlaku di Semua Fitur

- Seluruh data berada di ponsel Pengguna. Aplikasi tidak memakai izin internet dan tidak mengirim data ke pihak mana pun, kecuali berkas yang dibagikan sendiri oleh Pengguna lewat menu bagikan sistem.
- Perekaman selalu disertai tanda yang terlihat (notifikasi sedang merekam) selama berjalan.
- Satu perekaman pada satu waktu. Rekaman yang belum disimpan tidak pernah dihapus otomatis oleh aplikasi; hanya Pengguna yang dapat menghapusnya.
- Status rekaman dan berkasnya selalu berubah bersamaan; rekaman tidak pernah tercatat tersimpan sementara berkasnya belum selesai dipindahkan.
- Nama berkas dibuat otomatis dengan format `Rekaman_20261213_143005.mp4` dan tidak dapat diganti oleh Pengguna di V1. Format berkas adalah MP4.
- Tanggal ditampilkan dengan format `13 Des 2026`, tanggal-jam dengan format `13 Des 2026, 14.30 WIB`, dan durasi dengan format `mm:ss` atau `jj:mm:ss`. Zona waktu yang dipakai adalah WIB. Dalam bahasa Inggris, tanggal-jam tampil sebagai `13 Dec 2026, 14:30 WIB` dan angka desimal memakai titik.
- Pesan galat umum: gagal memuat → "Data rekaman belum dapat dimuat. Silakan coba lagi."; gagal menyimpan → "Pengaturan belum dapat disimpan. Silakan coba lagi."
- Teks pesan dalam bahasa Indonesia ditulis formal, singkat, dan tanpa tanda seru. Teks di dokumen ini adalah acuannya. Terjemahan bahasa Inggris mengikuti gaya yang sama dan tersimpan di `lib/l10n/app_en.arb`. Bahasa tampilan dipilih di Pengaturan (F06).
- Tombol tindakan nonaktif selama permintaan sedang diproses.

## 8. Hal yang Tidak Boleh Terjadi

| ID | Hal yang tidak boleh terjadi |
| --- | --- |
| TB-01 | Aplikasi mengirim rekaman, pengaturan, atau data lain milik Pengguna keluar dari ponsel tanpa tindakan Bagikan dari Pengguna |
| TB-02 | Aplikasi memakai izin internet, menampilkan iklan, memasang analitik, atau mengumpulkan data pribadi |
| TB-03 | Perekaman dimulai tanpa tindakan Pengguna atau tanpa izin perekaman layar dari sistem pada sesi tersebut |
| TB-04 | Perekaman berjalan tanpa tanda yang terlihat oleh Pengguna (notifikasi sedang merekam) |
| TB-05 | Rekaman masuk ke galeri tanpa tindakan **Simpan ke Galeri** dari Pengguna |
| TB-06 | Rekaman yang sudah disimpan ke galeri masih tersisa di aplikasi (salinan ganda) |
| TB-07 | Rekaman dihapus tanpa konfirmasi, atau dihapus otomatis oleh aplikasi |
| TB-08 | Rekaman berstatus `Rusak` diputar, dibagikan, atau disimpan ke galeri seolah utuh |
| TB-09 | Perekaman dimulai saat ruang kosong kurang dari 200 MB, atau dua perekaman berjalan bersamaan |
| TB-10 | Mikrofon dipakai saat pilihan sumber suara adalah Suara internal atau Tanpa suara |
| TB-11 | Status rekaman berpindah di luar tabel alur status di Bagian 5 |
| TB-12 | Pengguna melihat layar kosong tanpa penjelasan: setiap keadaan kosong, galat, atau rekaman tidak ditemukan wajib menampilkan pesan dan jalan kembali |

## 9. Data yang Dicatat

| Data | Isinya |
| --- | --- |
| Rekaman | Penanda unik (ID), nama berkas, waktu mulai (WIB), durasi, ukuran, status (`Merekam`, `Dijeda`, `Belum Disimpan`, `Rusak`), sumber suara (Suara internal / Mikrofon / Tanpa suara), preset kualitas saat direkam, gambar mini. Rekaman berstatus `Tersimpan` atau dihapus tidak lagi dicatat |
| Pengaturan | Preset kualitas (bawaan: Standar), sumber suara terakhir (bawaan: Suara internal; Mikrofon bila Android di bawah 10), hitung mundur (bawaan: hidup), bahasa tampilan (bawaan: Indonesia) |

Tidak ada data akun, lokasi, identitas perangkat, maupun data pemakaian yang dicatat.

## 10. Di Luar Cakupan V1

- Editor atau pemotong video.
- Kamera depan (facecam) pada rekaman.
- Coretan atau anotasi di layar saat merekam.
- Live streaming.
- Akun, penyimpanan awan, dan sinkronisasi antarperangkat.
- Tombol melayang di layar.
- Iklan dan analitik.
- Penggabungan suara internal dan mikrofon sekaligus.
- Ganti nama berkas.
- Bahasa tampilan selain Indonesia dan English.
- Pengaturan kualitas bebas (resolusi, fps, bitrate manual).
- Kebijakan privasi dan keterangan Data Safety untuk toko aplikasi (disiapkan saat rilis ke toko).

## 11. Keputusan yang Sudah Ditetapkan

| No | Keputusan | Ketetapan |
| --- | --- | --- |
| 1 | Bentuk keluaran V1 | Berkas pemasangan (APK) untuk dipasang sendiri oleh pemilik. Dibuat sesuai aturan toko aplikasi sejak awal agar rilis ke toko di kemudian hari tidak perlu mengubah perilaku produk |
| 2 | Biaya dan penyimpanan | Gratis sepenuhnya. Hasil rekaman tidak disimpan di penyimpanan awan; pengguna memilih menyimpan ke galeri ponselnya sendiri |
| 3 | Sumber suara | Pilih salah satu: Suara internal (bawaan), Mikrofon, atau Tanpa suara. Tidak ada opsi gabungan di V1 |
| 4 | Versi Android | Aplikasi mendukung Android 8.0 ke atas. Suara internal hanya tersedia di Android 10 ke atas |
| 5 | Kontrol saat merekam | Hanya lewat notifikasi (Jeda/Lanjut dan Berhenti) dan tampilan Sedang Merekam di Beranda; tanpa tombol melayang |
| 6 | Kualitas rekaman | Tiga preset: Hemat (720p, 30 fps), Standar (1080p, 30 fps, bawaan), Tinggi (1080p, 60 fps) |
| 7 | Hitung mundur dan penyimpanan hampir penuh | Hitung mundur 3 detik (dapat dimatikan). Rekaman berhenti otomatis dan tersimpan aman bila ruang kosong kurang dari 200 MB. Tidak ada batas durasi |
| 8 | Simpan ke Galeri | Memindahkan rekaman dari aplikasi ke folder `ForYou Recorder` di galeri, tanpa salinan ganda. Layar Hasil Rekaman hanya berisi rekaman yang belum disimpan |
| 9 | Rekaman yang belum disimpan | Tetap berada di daftar Hasil Rekaman sampai Pengguna menyimpan atau menghapusnya. Tidak ada penghapusan otomatis |
| 10 | Pasca-aksi | Berhenti → `/hasil/[id]`. Simpan atau Hapus → `/hasil`. Rekaman terlalu singkat (kurang dari 1 detik) → tetap di `/` |
| 11 | Berkas | Format MP4, nama otomatis `Rekaman_AAAAMMDD_JJMMDD.mp4` dalam WIB, tidak dapat diganti nama di V1 |
| 12 | Rekaman terhenti tak terduga | Dipulihkan sebagai `Belum Disimpan` bila dapat diputar, atau ditandai `Rusak` dan hanya dapat dihapus |
| 13 | Privasi dan izin | Tanpa izin internet, tanpa akun, tanpa iklan, tanpa analitik. Mikrofon hanya dipakai bila Pengguna memilih Mikrofon |
| 14 | Pemisahan ruang kerja dan rute | Satu ruang kerja (Pengguna) dengan layar terdedikasi untuk Beranda, Hasil Rekaman, Pratinjau, Pengaturan, dan Tentang |
| 15 | Halaman detail terdedikasi | Pratinjau rekaman dan Tentang berdiri sebagai layar tersendiri dengan alamat jelas, bukan menumpuk di satu layar utama |
| 16 | Target ukuran aplikasi | Di bawah 25 MB |

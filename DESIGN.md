---
version: 1.0
name: ForYou Recorder
description: Panduan desain esensial untuk ForYou Recorder yang selaras dengan docs/prd.md, berbasis Flutter dengan Material 3, ikon bawaan Material, dan token dari berkas Figma ForYou Recorder.
---
<!-- Saat merevisi DESIGN.md yang sudah ada, naikkan nilai version (mis. 1.0 -> 1.1). -->

# DESIGN.md · ForYou Recorder

Dokumen ini hanya mengatur **hal-hal esensial** agar seluruh layar terasa serasi, ringan, dan mudah dipindai: arah visual dan referensi, ekosistem komponen, token warna dan pemetaan ke tema Flutter, tipografi, kerangka layar, serta batas kualitas wajib. Sumber kebenaran visual adalah berkas Figma ForYou Recorder (halaman 01 Design system, 02 Layar dan state, 03 Komponen). Nilai di dokumen ini diambil dari berkas itu. Bila ada selisih, ikuti Figma, lalu perbarui dokumen ini. Di luar aturan inti, agent bebas menyusun komposisi tiap layar selama tetap di dalam token.

Acuan Figma: https://www.figma.com/design/5fFQvzlNQ5UrZY0D4R8Vzd/ForYou-Recorder

---

## 1. Arah Visual, Referensi Personal & Prinsip Inti

- **Karakter**: tenang, bersih, dan langsung ke inti. Satu layar punya satu hal utama (siap merekam, sedang merekam, daftar rekaman). Kesannya ringan seperti aplikasi bawaan Android, bukan aplikasi penuh fitur.
- **Referensi Visual & Elemen yang Diadaptasi**:
  - **Sumber acuan**: berkas Figma ForYou Recorder buatan pemilik proyek (38 frame layar, token, dan komponen), dengan gaya Material 3 baseline berwarna ungu.
  - **Yang diadaptasi**: kanvas lembut dengan kartu berwarna container yang bersudut besar (12 sampai 28); tombol utama berbentuk pil penuh; kartu "hero" berwarna aksen pada Beranda dan berwarna galat lembut saat merekam; pilihan sumber suara berbentuk kartu radio; navigasi bawah dengan indikator pil dan lencana jumlah; satu baris jaminan privasi, "Rekaman tetap di perangkat ini.", di bawah tombol utama.
- **Kedalaman Permukaan (*Surface Hierarchy*)**: latar layar memakai `surface/canvas`. Konten (kartu pilihan, baris rekaman, kartu keterangan) duduk di atas `surface/card` atau `surface/raised`, tanpa bayangan berat dan tanpa garis tepi tebal. Kedalaman dibuat dari selisih warna permukaan, bukan dari bayangan.
- **Mudah Dipindai (*Scannable First*)**: informasi kunci selalu jadi titik fokus pertama: status perekaman (**Siap merekam / Merekam / Dijeda**), pewaktu durasi, sumber suara aktif, dan satu aksi utama per layar.
- **Mode Tema**: tema terang saja. Mode gelap ada di Di Luar Cakupan V1 dan tidak ada di Figma.

---

## 2. Ekosistem Komponen UI

Bangun seluruh tampilan dengan **Flutter + Material 3 (`useMaterial3: true`) + ikon bawaan `Icons.*`**. Tanpa pustaka UI atau paket ikon tambahan, agar APK tetap di bawah 25 MB.

1. **Komponen Material bawaan** (cantumkan hanya yang dibutuhkan layar PRD) dan pasangannya di Figma halaman 03:

   | Komponen Figma | Widget Flutter | Catatan |
   | --- | --- | --- |
   | Tombol: Utama, Garis, Tonal, Destruktif, Teks, Nonaktif | `FilledButton`, `OutlinedButton`, `FilledButton.tonal`, `FilledButton` dengan warna galat, `TextButton`, tombol dengan `onPressed: null` | Bentuk pil (`StadiumBorder`), tinggi minimal 48 |
   | Pesan: Informasi, Galat, Berhasil | Kontainer kustom (`Container` + `Row`) | Ikon di kiri, teks di kanan, sudut 20 |
   | Dialog hapus | `AlertDialog` | Dua tombol: **Batal** dan **Hapus** |
   | Bilah aplikasi: Utama, Turunan | `AppBar` | Turunan punya tombol kembali |
   | Navigasi bawah (3 tujuan) | `NavigationBar` + `Badge` | Lencana jumlah pada Hasil Rekaman |
   | Item rekaman, thumbnail (Jam, Catatan, Rusak) | Kartu kustom (`InkWell` + `Row`) | Thumbnail 56 dp bersudut 12 |
   | Pilihan radio (Dipilih, Biasa, Nonaktif) | Kartu kustom berisi `Radio` | Seluruh kartu dapat diketuk |
   | Sakelar pengaturan (Aktif, Mati) | `Switch` di dalam kartu | |
   | Status rekaman (Merekam, Dijeda, Belum disimpan, Rusak) | Pil kecil kustom | Selalu ikon atau teks, bukan hanya warna |
   | Notifikasi berhasil singkat | `SnackBar` | Satu jenis, durasi sekitar 4 detik |

2. **Pola komposit** (kartu hero status, kartu keterangan rekaman, pemutar pratinjau, banner peringatan) disusun dari widget di atas. Jangan menambah paket komponen pihak ketiga.
3. **Ikon semantik**: pakai `Icons.*` ukuran 24 untuk navigasi dan aksi, 20 untuk baris keterangan. Ikon yang dipakai di Figma antara lain suara internal (speaker), mikrofon, tanpa suara (mute), kualitas (speed), privasi (perisai), informasi, peringatan, rumah, galeri video, pengaturan, dan putar. Tanpa ilustrasi besar atau foto dekoratif. Gambar mini rekaman dibuat dari bingkai video atau penanda bawaan (Jam, Catatan, Rusak).

> **Kebebasan Agent**: agent boleh menambah widget Material lain yang relevan dengan fitur di `docs/prd.md`, selama tidak menambah paket UI berat dan tetap memakai token di Bagian 3 sampai 4.

---

## 3. Token Warna & Pemetaan ke Tema Flutter

Semua warna wajib berasal dari satu berkas tema (mis. `lib/theme/app_colors.dart` dan `lib/theme/app_theme.dart`). Jangan menulis nilai hex atau `Colors.*` langsung di widget layar.

### 3.1 Palet Permukaan & Aksi (dari variabel Figma)

| Token Figma | Hex | Peran Visual | Peran di `ColorScheme` |
| --- | --- | --- | --- |
| `surface/canvas` | `#FFFBFE` | Kanvas layar | `surface` |
| `surface/card` | `#F7F2FA` | Kartu biasa, baris rekaman | `surfaceContainerLow` |
| `surface/raised` | `#F3EDF7` | Kartu keterangan, navigasi bawah | `surfaceContainer` |
| `surface/high` | `#ECE6F0` | Pil status netral, permukaan tertinggi | `surfaceContainerHigh` |
| `surface/inverse` | `#313033` | Latar pemutar, SnackBar | `inverseSurface` |
| `text/primary` | `#1D1B20` | Teks utama | `onSurface` |
| `text/secondary` | `#49454F` | Metadata dan label sekunder | `onSurfaceVariant` |
| `text/inverse` | `#F5EFF7` | Teks di atas permukaan inverse | `onInverseSurface` |
| `border/subtle` | `#CAC4D0` | Garis tepi halus | `outlineVariant` |
| `border/strong` | `#79747E` | Garis tepi tombol garis, kontrol tidak dipilih | `outline` |
| `accent/primary` | `#6750A4` | Aksi utama, nav aktif, pilihan terpilih | `primary` |
| `accent/on-primary` | `#FFFFFF` | Teks dan ikon di atas aksen | `onPrimary` |
| `accent/container` | `#EADDFF` | Kartu hero, pilihan terpilih, indikator nav | `primaryContainer` |
| `accent/on-container` | `#21005D` | Teks di atas kartu aksen | `onPrimaryContainer` |
| `feedback/error` | `#B3261E` | Galat, tombol destruktif solid | `error` |
| `feedback/on-error` | `#FFFFFF` | Teks di atas galat solid | `onError` |
| `feedback/error-container` | `#F9DEDC` | Kartu hero saat merekam, pesan galat | `errorContainer` |
| `feedback/on-error-container` | `#410E0B` | Teks di atas kontainer galat | `onErrorContainer` |
| `state/disabled-surface` | `#E9E3EA` | Tombol nonaktif | Ekstensi tema (3.3) |
| `state/disabled-text` | `#625D67` | Teks tombol nonaktif | Ekstensi tema (3.3) |

Catatan: `secondary`, `tertiary`, dan peran lain yang wajib diisi `ColorScheme` tetapi tidak dipakai Figma diisi dengan nilai baseline Material 3 (mis. `secondary` `#625B71`) dan **tidak boleh dipakai** di layar. Bangun `ColorScheme` secara eksplisit (`ColorScheme(brightness: Brightness.light, ...)`), bukan `ColorScheme.fromSeed`, supaya hex persis sama dengan Figma.

> **Tombol destruktif**: **Hapus** dan **Berhenti** memakai gaya solid `feedback/error` dengan teks `feedback/on-error` agar konsekuensinya tegas. Hanya satu tombol solid berwarna `primary` atau `error` per konteks layar.

### 3.2 Warna Semantik Status

Sesuai status rekaman di `docs/prd.md` Bagian 5. Warna hanya penguat dan selalu berpasangan dengan teks atau ikon.

| Status | Latar | Teks / ikon | Catatan |
| --- | --- | --- | --- |
| `Merekam` | `feedback/error-container` | `feedback/on-error-container` | Terlihat di kartu hero layar Sedang Merekam, dengan ikon titik rekam dan label **Merekam** |
| `Dijeda` | `accent/container` | `accent/on-container` | Mengikuti frame Dijeda di Figma (panel ungu, bukan merah) |
| `Belum Disimpan` | `surface/high` | `text/secondary` | Pil dengan ikon informasi dan label **Belum disimpan** |
| `Rusak` | `feedback/error-container` | `feedback/error` | Label **Rusak** berwarna galat pada baris daftar dan thumbnail peringatan |
| `Tersimpan` | Tidak ada tampilan | Tidak ada | Status final: rekaman keluar dari aplikasi |

### 3.3 Pemetaan ke Flutter

- Satu kelas `AppColors` berisi konstanta di atas. `AppTheme.light` membangun `ThemeData(useMaterial3: true, colorScheme: ...)` dari konstanta itu.
- Token yang tidak punya peran di `ColorScheme` (`state/disabled-surface`, `state/disabled-text`, serta warna status di 3.2) dimasukkan ke satu `ThemeExtension<AppStatusColors>` dan dibaca lewat `Theme.of(context).extension<AppStatusColors>()`.
- Tombol nonaktif memakai `ButtonStyle` dengan `disabledBackgroundColor` dan `disabledForegroundColor` dari token di atas.
- Skala jarak dan sudut dibuat sebagai konstanta (`AppSpacing`, `AppRadius`), bukan angka di widget.

---

## 4. Tipografi, Bahasa & Ukuran Esensial

- **Huruf**: Roboto (font bawaan Android). **Jangan** memakai paket `google_fonts` atau mengunduh font saat berjalan, karena aplikasi tidak boleh memakai internet (TB-02). Tanpa berkas font tambahan sehingga ukuran APK tidak bertambah.
- **Skala tipografi** (dari Figma `ForYou/*`) dan pemetaannya ke `TextTheme`. `height` di Flutter sama dengan tinggi baris dibagi ukuran font (mis. 52 / 45).

  | Gaya Figma | Ukuran / tinggi baris | Bobot | Letter spacing | Peran `TextTheme` |
  | --- | --- | --- | --- | --- |
  | Display | 45 / 52 | 400 | 0 | `displayMedium` |
  | Headline | 32 / 40 | 400 | 0 | `headlineLarge` |
  | Title | 22 / 28 | 400 | 0 | `titleLarge` |
  | Subtitle | 16 / 24 | 500 | 0.15 | `titleMedium` |
  | Body | 14 / 20 | 400 | 0.25 | `bodyMedium` |
  | Label | 14 / 20 | 500 | 0.1 | `labelLarge` |
  | Caption | 12 / 16 | 400 | 0.4 | `bodySmall` |
  | Eyebrow | 11 / 16 | 500 | 0.5 | `labelSmall` |
  | Timer | 56 / 64 | 400 | -0.25 | Gaya kustom `AppTextStyles.timer`, bukan `displayLarge` |

- **Angka**: pewaktu, durasi, ukuran berkas, dan tanggal memakai angka rata (`FontFeature.tabularFigures()`). Format sesuai PRD: `00:01:25`, `01:25`, `84 MB`, `13 Des 2026, 14.30 WIB`.
- **Hirarki**: sentence case. Eyebrow (huruf kapital kecil berwarna aksen, mis. **PENYIMPANAN LOKAL**, **PEREKAMAN LAYAR**) hanya untuk label bagian di atas judul layar. Judul layar memakai Headline, judul kartu memakai Title atau Subtitle, isi memakai Body, metadata memakai Caption.
- **Bahasa**: Indonesia (`id`, bawaan) dan English (`en`), dipilih di Pengaturan memakai pola kartu radio yang sama dengan Kualitas rekaman. Teks tersimpan di berkas ARB `lib/l10n`, bukan di widget.
- **Spasi**: skala 4, 8, 12, 16, 20, 24, 32, 40, 48 (token `spacing/*`). **Sudut**: 12, 16, 20, 24, 28, dan penuh (token `radius/*`). Nilai sudut dan jarak persis tiap komponen diambil dari Figma saat mengimplementasikan.
- **Target sentuh & lebar**: target sentuh minimal 48 dp. Desain acuan 393 dp, dan tata letak wajib tetap rapi serta tanpa overflow pada lebar 360 dp. Teks tidak terpotong pada skala font sistem 130%.

---

## 5. Arsitektur Visual per Layar

Satu ruang kerja (Pengguna), dipetakan 1-ke-1 dengan Peta Rute di `docs/prd.md`.

| Area | Pola Kerangka (*Shell*) | Navigasi & Komposisi Utama |
| --- | --- | --- |
| **Ruang Kerja Pengguna** (`/`, `/hasil`, `/pengaturan`) | **Bottom Navigation Shell**: `AppBar` judul + isi + `NavigationBar` | Tiga tujuan: **Beranda**, **Hasil Rekaman**, **Pengaturan**. Tujuan aktif memakai indikator pil `accent/container`. Lencana jumlah rekaman belum tersimpan pada ikon Hasil Rekaman. `AppBar` Beranda berjudul "ForYou Recorder". |
| **Layar turunan** (`/hasil/[id]`, `/pengaturan/tentang`, `/tidak-ditemukan`) | **Detail Shell**: `AppBar` dengan tombol kembali, tanpa `NavigationBar` | Judul layar di bilah atas (mis. "Pratinjau Rekaman"). |

### Pola Layar & Dialog

- **Beranda** (`/`):
  - *Siap merekam*: kartu hero `accent/container` bersudut 28 berisi ikon rekam dalam lingkaran putih, judul **Siap merekam**, dan satu kalimat arahan. Di bawahnya: judul "Sumber suara", tiga kartu radio (**Suara internal** terpilih, **Mikrofon**, **Tanpa suara**), baris kualitas rekaman yang dapat diketuk menuju Pengaturan, tombol pil penuh **Mulai Rekam**, lalu baris jaminan privasi.
  - *Hitung mundur*: angka 3, 2, 1 besar di tengah.
  - *Sedang Merekam / Dijeda*: eyebrow **PEREKAMAN LAYAR**, judul **Sedang Merekam**, kartu hero `feedback/error-container` berisi penanda status dan pewaktu bergaya Timer, kartu keterangan sumber suara dan kualitas, lalu dua tombol sejajar: **Jeda** (garis) dan **Berhenti** (destruktif solid). Pilihan sumber suara tidak ditampilkan karena tidak dapat diubah saat merekam.
  - *Peringatan di Beranda* (izin ditolak, ruang kurang dari 200 MB, kualitas disesuaikan, rekaman terlalu singkat, gagal mulai, Android di bawah 10, izin mikrofon ditolak): memakai komponen **Pesan** di atas isi layar. Teks persis mengikuti PRD.
- **Hasil Rekaman** (`/hasil`): eyebrow **PENYIMPANAN LOKAL**, judul layar, jumlah rekaman, banner informasi bahwa rekaman belum ada di galeri, lalu daftar item rekaman terbaru di atas. Item berisi thumbnail, nama berkas, tanggal-jam WIB, durasi dan ukuran, serta panah. Item **Rusak** menampilkan label **Rusak** berwarna galat. Daftar tanpa paginasi dan tanpa filter. Keadaan kosong dan gagal memuat memakai komponen Pesan atau kartu tengah dengan ikon, satu kalimat, dan satu tombol.
- **Pratinjau Rekaman** (`/hasil/[id]`): pemutar bersudut besar di atas latar `surface/inverse` dengan tombol putar, penggeser, dan waktu; pil status **Belum disimpan**; kartu keterangan dua kolom (durasi, ukuran, sumber suara, kualitas); tombol **Simpan ke Galeri** (utama), lalu **Bagikan** (garis) dan **Hapus** (destruktif) berdampingan. Pada rekaman **Rusak**, hanya tombol **Hapus** yang tampil.
- **Dialog Aksi**: konfirmasi hapus memakai `AlertDialog` dengan teks persis PRD dan dua tombol (**Batal**, **Hapus** solid destruktif). Keadaan **Sedang menyimpan** dan **Berhenti otomatis** memakai pola layar Pratinjau dengan tombol dinonaktifkan dan Pesan yang sesuai.
- **Pengaturan** (`/pengaturan`): kartu pilihan preset kualitas (**Hemat**, **Standar**, **Tinggi**) bergaya radio, kartu sakelar **Hitung mundur 3 detik**, dan tautan ke Tentang dan Catatan. Perubahan tersimpan otomatis. Kegagalan menyimpan memakai komponen Pesan galat.
- **Tentang dan Catatan** (`/pengaturan/tentang`): kartu berisi nama dan versi aplikasi, pernyataan privasi, dan daftar catatan pemakaian sesuai PRD.
- **Layar Khusus**: **Rekaman Tidak Ditemukan** (`/tidak-ditemukan`) tampil sebagai kartu tengah dengan ikon, pesan persis PRD, dan tombol **Kembali ke Hasil Rekaman**.
- **Elemen milik sistem Android** (dialog izin notifikasi, izin perekaman layar, izin mikrofon, dan menu bagikan di halaman Figma 02 dengan awalan "Android") hanya acuan alur. Dialog dan menu itu dirender oleh sistem dan **tidak dibuat ulang**. Yang dibuat aplikasi: tiga notifikasi (**Merekam**, **Dijeda**, **Penyimpanan hampir penuh**) dengan tombol aksi sesuai PRD.

---

## 6. Guardrails Kualitas, Umpan Balik & Aksesibilitas

Aturan yang tidak boleh dilanggar saat merancang atau mengimplementasikan layar mana pun:

1. **Empat Keadaan Wajib**: setiap layar yang memuat data punya tampilan untuk **Memuat**, **Kosong**, **Galat**, dan **Memproses**. Keadaan Memuat belum punya frame di Figma: pakai indikator progres sederhana (`CircularProgressIndicator`), tanpa skeleton, karena data rekaman bersifat lokal dan cepat. Memproses berarti tombol nonaktif selama permintaan berjalan, dengan teks atau indikator yang jelas.
2. **Hierarki Umpan Balik**:
   - Notifikasi berhasil pasca-aksi ("Rekaman disimpan ke galeri.", "Rekaman dihapus.") memakai `SnackBar`.
   - Peringatan atau galat yang menetap di layar memakai komponen **Pesan** (Informasi, Galat, Berhasil).
   - Konfirmasi tindakan berisiko (hapus) memakai `AlertDialog`.
3. **Kepatuhan Teks & Istilah PRD**: nama status, label tombol, dan pesan galat, kosong, atau berhasil wajib mengikuti teks persis `docs/prd.md`, dalam bahasa Indonesia formal, singkat, sopan, dan tanpa tanda seru. Terjemahan English mengikuti gaya yang sama. Bila teks di Figma berbeda, ikuti PRD dan laporkan selisihnya.
4. **Aksesibilitas Dasar**: warna status selalu berpasangan dengan teks atau ikon; setiap ikon tanpa teks punya `semanticLabel` atau `Semantics`; kartu radio dan sakelar dapat dibaca pembaca layar beserta statusnya (terpilih, aktif); fokus dan urutan baca mengikuti urutan visual; pewaktu tidak diumumkan tiap detik ke pembaca layar.
5. **Satu Aksi Primer per Konteks**: satu tombol solid menonjol per layar. Aksi pendukung memakai gaya garis, tonal, atau teks. Tombol destruktif solid hanya untuk **Berhenti** (saat merekam), **Hapus**, dan konfirmasi hapus.
6. **Kecocokan dengan Figma**: setiap layar dibandingkan dengan screenshot frame Figma-nya di perangkat atau emulator sebelum dinyatakan selesai. Selisih render font dan bayangan kecil dapat diterima, selisih jarak, warna, dan ukuran harus diperbaiki.
7. **Ringan**: tanpa animasi berat, tanpa gambar besar, tanpa paket UI tambahan. Setelah menambah dependensi, periksa ukuran APK rilis tetap di bawah 25 MB.

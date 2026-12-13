# ForYou Recorder

[![Rilis terbaru](https://img.shields.io/github/v/release/rezkyrevansyah/foryou-recorder?label=rilis)](https://github.com/rezkyrevansyah/foryou-recorder/releases/latest)
[![CI](https://github.com/rezkyrevansyah/foryou-recorder/actions/workflows/ci.yml/badge.svg)](https://github.com/rezkyrevansyah/foryou-recorder/actions/workflows/ci.yml)
[![Lisensi: MIT](https://img.shields.io/badge/lisensi-MIT-green.svg)](LICENSE)
![Android 8.0+](https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android&logoColor=white)
![Ukuran APK](https://img.shields.io/badge/APK-~17%20MB-blue)
![Tanpa izin INTERNET](https://img.shields.io/badge/izin-tanpa%20INTERNET-success)

**Perekam layar Android yang gratis dan ringan, dengan pilihan sumber suara yang jelas: suara internal, mikrofon, atau tanpa suara.**
Tanpa iklan, tanpa akun, tanpa analitik, tanpa cloud. Rekaman tidak pernah keluar dari ponsel kecuali Anda sendiri yang membagikannya.

[English](README.md) | Bahasa Indonesia

<p align="center">
  <img src="docs/images/id/home.png" width="22%" alt="Beranda dengan pilihan sumber suara">
  <img src="docs/images/id/recording.png" width="22%" alt="Sedang merekam dengan tombol jeda dan berhenti">
  <img src="docs/images/id/preview.png" width="22%" alt="Pratinjau dengan simpan ke galeri, bagikan, dan hapus">
  <img src="docs/images/id/settings.png" width="22%" alt="Pengaturan kualitas, hitung mundur, dan bahasa">
</p>

## Unduh

Ambil APK terbaru di [halaman Releases](https://github.com/rezkyrevansyah/foryou-recorder/releases/latest).

| Perangkat Anda | Berkas |
| - | - |
| Sebagian besar ponsel keluaran 2017 ke atas | `ForYouRecorder-<versi>-arm64-v8a.apk` |
| Ponsel lama 32 bit | `ForYouRecorder-<versi>-armeabi-v7a.apk` |
| Emulator dan sebagian Chromebook | `ForYouRecorder-<versi>-x86_64.apk` |

Anda mungkin perlu mengizinkan pemasangan dari peramban atau pengelola berkas ("Pasang aplikasi tidak dikenal"). Dibutuhkan Android 8.0 atau lebih baru.

### Verifikasi unduhan

Setiap rilis menyertakan `SHA256SUMS.txt`. Periksa berkas dan sertifikat penandatangan sebelum memasang:

```text
sha256sum -c SHA256SUMS.txt
apksigner verify --print-certs ForYouRecorder-<versi>-arm64-v8a.apk
```

Sidik jari SHA-256 sertifikat rilis adalah sebagai berikut. Bila berbeda, jangan pasang APK tersebut.

```text
80:8F:4D:C6:59:86:EE:DC:19:14:71:50:DB:7B:24:33:8B:CF:B8:AA:F8:81:F0:01:08:75:01:A9:37:0D:03:46
```

## Fitur

- **Pilih suara sendiri.** Suara internal (Android 10 ke atas), mikrofon, atau tanpa suara. Pilihan terakhir diingat.
- **Tiga preset kualitas.** Hemat (720p, 30 fps), Standar (1080p, 30 fps), dan Tinggi (1080p, 60 fps), lengkap dengan perkiraan ukuran per menit.
- **Kontrol dari notifikasi.** Jeda, lanjut, dan berhenti tanpa membuka aplikasi. Perekaman berjalan sebagai layanan latar depan dengan notifikasi yang selalu tampil.
- **Hitung mundur 3 detik** yang dapat dimatikan.
- **Bahasa Indonesia atau English.** Pilih bahasa antarmuka di Pengaturan. Pilihan langsung berlaku, termasuk pada notifikasi perekaman.
- **Anda yang memutuskan.** Simpan ke galeri (`Movies/ForYou Recorder`), bagikan lewat menu bagikan sistem, atau hapus dengan konfirmasi. Tidak ada yang dihapus otomatis.
- **Aman saat ruang menipis.** Rekaman tidak dimulai bila ruang kosong kurang dari 200 MB, dan berhenti sendiri dengan berkas tetap utuh bila ruang turun di bawah 200 MB.
- **Rekaman rusak ditandai** dan tidak dapat diputar, dibagikan, atau disimpan, sehingga berkas rusak tidak pernah masuk ke galeri.

## Privasi

ForYou Recorder dibuat agar klaimnya dapat Anda periksa sendiri.

- Aplikasi **tidak** meminta izin `INTERNET`. Aplikasi tidak bisa mengirim data ke mana pun.
- Tanpa iklan, tanpa analitik, tanpa pelaporan galat, tanpa akun.
- Cadangan cloud dimatikan, jadi rekaman tidak ikut tersalin ke akun Google Anda.
- Rekaman yang belum disimpan berada di penyimpanan pribadi aplikasi sampai Anda menyimpan, membagikan, atau menghapusnya.
- Mikrofon hanya dipakai bila Anda memilih "Mikrofon". Izin perekaman layar diminta pada setiap sesi.

Periksa izin APK mana pun dengan alat Android SDK:

```text
aapt dump permissions ForYouRecorder-<versi>-arm64-v8a.apk
```

## Batasan yang diketahui

- Video mengikuti orientasi saat rekaman dimulai. Memutar ponsel di tengah rekaman tidak mengubah ukuran video.
- Bila Android menutup paksa aplikasi saat merekam, berkas yang belum selesai tidak dapat diputar dan ditandai rusak.
- Sebagian aplikasi (misalnya layanan streaming dengan DRM) memblokir perekaman layar dan suara. Ini aturan Android.
- Suara internal butuh Android 10 ke atas. Di Android 8 dan 9 pakai mikrofon atau rekam tanpa suara.

## Membangun dari kode sumber

Kebutuhan: Flutter 3.44 atau lebih baru, JDK 17 atau lebih baru, dan Android SDK dengan platform 36. Uji di perangkat fisik, karena suara internal dan izin perekaman layar tidak andal di emulator.

```text
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

APK rilis harus dibangun per arsitektur. APK universal berukuran sekitar 45 MB, sedangkan build arm64 sekitar 17 MB.

Tanpa kunci tanda tangan, build rilis memakai kunci debug supaya kontributor tetap bisa menjalankannya. Rilis resmi ditandatangani dengan kunci pribadi yang disimpan di luar repo ini.

## Dokumen proyek

| Dokumen | Fungsi |
| - | - |
| [docs/prd.md](docs/prd.md) | Kebutuhan produk: layar, status, fitur F01 sampai F07, aturan TB-01 sampai TB-12 |
| [DESIGN.md](DESIGN.md) | Token desain dan pola antarmuka |
| [docs/keputusan-teknis.md](docs/keputusan-teknis.md) | Alasan setiap pilihan teknis |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Cara melapor masalah dan mengirim perubahan |
| [SECURITY.md](SECURITY.md) | Cara melaporkan celah keamanan |
| [CHANGELOG.md](CHANGELOG.md) | Riwayat rilis |

## Cara kerja

Mesin perekam ditulis langsung dengan Kotlin tanpa plugin: `MediaProjection` menangkap layar, `MediaCodec` menyandikan video H.264 dan suara AAC, dan `MediaMuxer` menulis berkas MP4. Lapisan tipis saluran platform menghubungkannya ke antarmuka Flutter. Alasan lengkapnya ada di [docs/keputusan-teknis.md](docs/keputusan-teknis.md).

## Dukung proyek ini

ForYou Recorder gratis, tanpa iklan, dan tanpa pelacakan. Bila aplikasi ini bermanfaat, Anda dapat mendukung pengembangannya lewat [Saweria](https://saweria.co/niceguypan). Dukungan bersifat sukarela, dan aplikasi berfungsi sama tanpa itu.

## Lisensi

[MIT](LICENSE) © 2026 M. Rezky Revansyah Suprihono

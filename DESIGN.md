---
version: 2.0
name: ForYou Recorder
description: Panduan desain ForYou Recorder yang selaras dengan docs/prd.md. Tampilan minimalis dan modern, komponen digambar sendiri di atas Flutter tanpa gaya Material, font Inter dan ikon Lucide dibundel.
---
<!-- Saat merevisi DESIGN.md yang sudah ada, naikkan nilai version (mis. 2.0 -> 2.1). -->

# DESIGN.md · ForYou Recorder

Dokumen ini mengatur hal-hal esensial agar seluruh layar terasa serasi, ringan, dan mudah dipindai: arah visual, komponen, token, tipografi, kerangka layar, dan batas kualitas. Versi 2.0 menggantikan desain Material 3 ungu dari berkas Figma versi 1.0. Berkas Figma lama tidak lagi menjadi acuan. Sumber kebenaran visual adalah kode di `lib/theme` dan `lib/widgets`, dan dokumen ini menjelaskannya.

---

## 1. Arah Visual dan Prinsip Inti

- **Karakter**: modern, tenang, dan minimalis. Banyak ruang kosong, garis tipis, satu aksen hijau, dan tipografi yang tegas. Satu layar punya satu hal utama.
- **Tanpa gaya Material**: tombol, baris pilihan, sakelar, navigasi bawah, dialog, dan pemberitahuan digambar sendiri. `MaterialApp` dan `Scaffold` hanya dipakai sebagai rangka tak terlihat (rute, navigasi, dan teks bawaan). Tidak ada riak, bayangan, atau pil indikator Material.
- **Kedalaman**: latar `kanvas`, konten di atas `permukaan` putih dengan garis tipis `garis`. Kedalaman dibuat dari garis dan selisih warna, bukan bayangan.
- **Satu aksen**: hijau berarti aktif dan siap (status siap, sakelar hidup, tab aktif). Merah berarti merekam atau tindakan menghapus. Kuning berarti perhatian (ruang kurang, rekaman belum disimpan). Warna status selalu berpasangan dengan teks atau ikon.
- **Mudah dipindai**: informasi kunci jadi fokus pertama: status siap, pewaktu, sumber suara aktif, dan satu aksi utama per layar.
- **Mode tema**: tema terang saja. Mode gelap ada di Di Luar Cakupan V1.

---

## 2. Komponen

Semua komponen ada di `lib/widgets` dan memakai token di `lib/theme`. Tanpa pustaka UI atau paket ikon tambahan.

| Komponen | Berkas | Catatan |
| --- | --- | --- |
| Area ketuk | `tekan.dart` | Meredup sebentar saat ditekan, tanpa riak. Dasar semua kontrol. |
| Tombol | `tombol.dart` | Kapsul datar, tinggi 52. Gaya: utama (tinta), garis, bahaya (merah solid), bahaya lembut, teks. Nonaktif berlatar abu-abu. |
| Tombol rekam | `tombol_rekam.dart` | Lingkaran 84 dp berlatar tinta dengan titik merah dan label di bawahnya. Satu-satunya fokus Beranda. |
| Penanda status | `pil_status.dart`, `titik_status.dart` | Satu baris selebar teksnya: titik berwarna dan teks. Hijau berkedip saat siap, kuning bila ruang kurang, merah berkedip saat merekam, abu-abu saat dijeda. Berhenti berkedip bila animasi dimatikan di sistem. |
| Kelompok baris | `grup_baris.dart` | Satu kotak bergaris tipis berisi baris dengan pemisah halus. Dipakai untuk sumber suara, kualitas, bahasa, dan tautan. |
| Baris pilihan | `pilihan_radio.dart`, `kotak_ikon.dart` | Ikon dalam kotak 36 dp, judul, keterangan, dan radio bulat. Terpilih: kotak ikon berlatar tinta dan radio terisi. |
| Baris sakelar | `kartu_sakelar.dart` | Sakelar 48 x 28, hijau saat hidup. |
| Baris tautan | `kartu_tautan.dart` | Ikon, judul, keterangan, dan panah. |
| Pesan | `banner_pesan.dart` | Baris datar berlatar lembut: merah untuk galat, abu-abu untuk informasi. |
| Keadaan kosong atau galat | `kartu_keadaan.dart` | Ikon dalam lingkaran, judul, pesan, dan satu tombol jalan kembali (TB-12). |
| Item rekaman | `item_rekaman.dart`, `thumbnail_rekaman.dart` | Kartu bergaris tipis, thumbnail 48 x 56 bersudut 12. |
| Navigasi bawah | `nav_bawah.dart` | Bar datar dengan garis atas, ikon garis tipis, label kecil, titik hijau di bawah tab aktif, dan lencana merah berisi jumlah pada Hasil Rekaman. |
| Header layar turunan | `header_layar.dart` | Tombol kembali dan judul, untuk Pratinjau dan Tentang. |
| Dialog konfirmasi | `dialog_konfirmasi.dart` | Kartu putih bersudut 24 di atas latar gelap 40%, dua tombol sejajar: Batal (garis) dan aksi (merah solid). |
| Pemberitahuan singkat | `toast_app.dart` | Kapsul tinta di atas navigasi, bertahan 3 detik, tidak dipersingkat oleh pengaturan animasi sistem. |
| Pemutar video | `pemutar_video.dart`, `bilah_posisi.dart` | Latar hitam bersudut 20, tombol putar atau jeda, waktu, dan bilah posisi yang bisa diketuk dan digeser. |
| Penanda memuat | `memuat.dart` | Busur tipis berputar. |

**Ikon**: font Lucide (ISC), hanya glyph yang dipakai, ada di `assets/fonts/Lucide.ttf` dan dipetakan di `lib/theme/app_ikon.dart`. Ukuran 18 sampai 22 untuk aksi dan baris. Tanpa ilustrasi atau foto dekoratif.

---

## 3. Token Warna

Semua warna ada di `lib/theme/app_colors.dart`. Jangan menulis hex atau `Colors.*` langsung di widget layar.

| Token | Hex | Peran |
| --- | --- | --- |
| `kanvas` | `#FAFAF8` | Latar layar |
| `permukaan` | `#FFFFFF` | Kartu, baris, dan dialog |
| `permukaanRedup` | `#F3F3F0` | Latar kotak ikon, pesan informasi, dan tombol nonaktif |
| `garis` | `#E7E7E2` | Garis tepi dan pemisah |
| `garisKuat` | `#CFCFC8` | Radio kosong, sakelar mati, tombol garis |
| `tinta` | `#141414` | Tombol utama, tombol rekam, ikon aktif, toast |
| `teks` | `#171717` | Teks utama |
| `teksKedua` | `#66665F` | Teks pendukung (kontras 5,3 : 1 di atas putih) |
| `teksRedup` | `#A3A39C` | Hanya ikon dan hiasan, bukan teks yang harus dibaca |
| `hijau`, `hijauLembut`, `hijauTeks` | `#16A34A`, `#E6F5EB`, `#0D7A35` | Siap, aktif, sakelar hidup |
| `kuning`, `kuningLembut`, `kuningTeks` | `#D97706`, `#FDF1DC`, `#8F4B00` | Ruang kurang, belum disimpan |
| `merah`, `merahLembut`, `merahTeks` | `#DC2626`, `#FCE9E9`, `#9F1B1B` | Merekam, galat, hapus |
| `hitamVideo`, `putihVideo` | `#0B0B0B`, `#F5F5F2` | Pemutar video |

Tema Flutter (`lib/theme/app_theme.dart`) hanya mengatur font, warna latar, dan transisi halaman untuk rangka Material.

---

## 4. Tipografi, Bahasa, dan Ukuran

- **Huruf**: Inter, tiga bobot (400, 500, 600), subset Latin, dibundel di `assets/fonts` sekitar 50 KB per bobot. Jangan memakai `google_fonts` atau mengunduh font saat berjalan (TB-02). Lisensi OFL ada di `assets/fonts/LICENSE-Inter.txt`.
- **Skala** (`lib/theme/app_text.dart`):

  | Gaya | Ukuran / tinggi baris | Bobot | Dipakai untuk |
  | --- | --- | --- | --- |
  | `judulHalaman` | 28 / 34 | 600 | Judul layar dan nama aplikasi di Beranda |
  | `judul` | 20 / 26 | 600 | Judul kartu dan dialog |
  | `sub` | 16 / 22 | 500 | Judul bagian |
  | `isi` | 15 / 22 | 400 | Teks isi |
  | `label` | 15 / 20 | 500 | Judul baris |
  | `kecil` | 13 / 18 | 400 | Keterangan baris |
  | `labelKecil` | 12 / 16 | 500 | Eyebrow, label navigasi, catatan privasi |
  | `tombol` | 15 / 20 | 600 | Teks tombol |
  | `pewaktu` | 64 / 72 | 500 | Pewaktu rekaman dan angka hitung mundur |

- **Angka**: pewaktu dan durasi memakai angka rata (`FontFeature.tabularFigures()`). Format sesuai PRD: `00:01:25`, `01:25`, `84 MB`, `13 Des 2026, 14.30 WIB`.
- **Bahasa**: Indonesia (`id`, bawaan) dan English (`en`), dipilih di Pengaturan. Teks tersimpan di berkas ARB `lib/l10n`, bukan di widget.
- **Spasi**: 4, 8, 12, 16, 20, 24, 32, 40 (`AppSpacing`). **Sudut**: 12, 16, 20, 24, dan penuh (`AppRadius`).
- **Target sentuh dan lebar**: target sentuh minimal 48 dp untuk tombol dan baris. Tata letak rapi tanpa overflow pada lebar 360 dp dan teks sistem 130%.

---

## 5. Kerangka dan Layar

| Area | Kerangka | Komposisi |
| --- | --- | --- |
| Ruang kerja (`/`, `/hasil`, `/pengaturan`) | Isi layar di atas `NavBawah`, tanpa bilah judul. Tiap layar membuka dengan judul besarnya sendiri. | Tiga tab: Beranda, Hasil Rekaman, Pengaturan. |
| Layar turunan (`/hasil/[id]`, `/pengaturan/tentang`, `/tidak-ditemukan`) | `HeaderLayar` dengan tombol kembali, tanpa navigasi bawah. | Judul layar di header. |

- **Beranda siap**: baris atas berisi nama aplikasi dan penanda status satu baris (hijau berkedip "Siap merekam", atau kuning "Ruang penyimpanan kurang" bila ruang kosong di bawah 200 MB). Lalu judul **Sumber suara** dan kelompok tiga baris pilihan. Di bawahnya baris kualitas rekaman (ketuk membuka Pengaturan), tombol rekam bulat dengan label **Mulai Rekam**, dan satu baris jaminan privasi. Tombol rekam nonaktif bila ruang kurang. Pesan izin dan galat muncul sebagai Pesan di atas pilihan.
- **Hitung mundur**: eyebrow dan judul, angka besar dalam lingkaran bergaris tipis di tengah, ringkasan sesi, dan jaminan privasi.
- **Sedang Merekam dan Dijeda**: eyebrow, judul, dan keterangan di atas. Di tengah: penanda status (merah berkedip "Merekam" atau abu-abu "Dijeda") dan pewaktu 64 dp. Di bawah: ringkasan sesi, dua tombol sejajar **Jeda** atau **Lanjut** (garis) dan **Berhenti** (merah solid), lalu jaminan privasi. Pilihan sumber suara tidak tampil karena tidak dapat diubah saat merekam.
- **Hasil Rekaman**: eyebrow, judul, jumlah rekaman, pesan informasi bahwa rekaman belum ada di galeri, lalu daftar item terbaru di atas. Item **Rusak** berlabel merah. Tarik ke bawah untuk memuat ulang. Keadaan kosong dan gagal memuat memakai kartu keadaan dengan satu jalan kembali.
- **Pratinjau**: pemutar, penanda kuning **Belum disimpan**, kartu keterangan dua kolom, tombol **Simpan ke Galeri** (utama), lalu **Bagikan** (garis) dan **Hapus** (merah lembut) berdampingan. Rekaman **Rusak** hanya menampilkan **Hapus**.
- **Dialog hapus**: dialog konfirmasi dengan teks persis PRD dan tombol **Batal** serta **Hapus**.
- **Pengaturan**: kelompok kualitas (tiga baris radio), sakelar **Hitung mundur 3 detik**, kelompok **Bahasa**, dan tautan **Tentang dan Catatan**. Perubahan tersimpan otomatis.
- **Tentang dan Catatan**: identitas aplikasi dengan versi, kotak privasi, dan daftar catatan pemakaian.
- **Layar khusus**: **Rekaman Tidak Ditemukan** memakai kartu keadaan dengan tombol **Kembali ke Hasil Rekaman**.
- **Elemen milik sistem Android** (dialog izin notifikasi, izin perekaman layar, izin mikrofon, dan menu bagikan) dirender sistem dan tidak dibuat ulang. Yang dibuat aplikasi: tiga notifikasi (**Merekam**, **Dijeda**, **Penyimpanan hampir penuh**).

---

## 6. Guardrails Kualitas, Umpan Balik, dan Aksesibilitas

1. **Empat keadaan wajib**: layar yang memuat data punya tampilan **Memuat** (penanda `Memuat`), **Kosong**, **Galat**, dan **Memproses** (tombol nonaktif selama permintaan berjalan).
2. **Hierarki umpan balik**: pemberitahuan berhasil pasca-aksi ("Rekaman disimpan ke galeri.", "Rekaman dihapus.") memakai `ToastApp`. Peringatan atau galat yang menetap memakai `BannerPesan`. Konfirmasi tindakan berisiko memakai dialog konfirmasi.
3. **Teks dan istilah PRD**: nama status, label tombol, dan pesan wajib mengikuti `docs/prd.md`, dalam bahasa Indonesia formal, singkat, dan tanpa tanda seru. Terjemahan English mengikuti gaya yang sama. Satu teks baru di luar PRD: penanda **Ruang penyimpanan kurang** (English: **Storage space low**).
4. **Aksesibilitas**: warna status selalu berpasangan dengan teks atau ikon. Baris pilihan dan sakelar dibaca sebagai satu kontrol beserta statusnya. Titik berkedip dan penanda memuat berhenti bergerak bila animasi dimatikan di sistem. Pewaktu tidak diumumkan tiap detik. `teksRedup` tidak dipakai untuk teks yang harus dibaca.
5. **Satu aksi primer per konteks**: satu tombol solid menonjol per layar. Aksi pendukung memakai gaya garis atau teks. Merah solid hanya untuk **Berhenti** dan konfirmasi hapus. **Hapus** di Pratinjau memakai merah lembut.
6. **Verifikasi**: setiap layar dicek di perangkat Android fisik, dengan screenshot dari `adb`, pada Indonesia dan English.
7. **Ringan**: tanpa animasi berat dan tanpa gambar besar. Animasi hanya titik berkedip, penanda memuat, dan transisi singkat. Setelah menambah dependensi atau aset, periksa ukuran APK rilis tetap di bawah 25 MB.

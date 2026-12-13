// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'ForYou Recorder';

  @override
  String get sumberSuaraInternal => 'Suara internal';

  @override
  String get sumberSuaraInternalKet =>
      'Sebagian aplikasi memblokir perekaman suara internal.';

  @override
  String get sumberMikrofon => 'Mikrofon';

  @override
  String get sumberMikrofonKet => 'Suara dari sekitar perangkat.';

  @override
  String get sumberTanpaSuara => 'Tanpa suara';

  @override
  String get sumberTanpaSuaraKet => 'Rekam layar tanpa audio.';

  @override
  String get presetHemat => 'Hemat';

  @override
  String get presetStandar => 'Standar';

  @override
  String get presetTinggi => 'Tinggi';

  @override
  String presetPerkiraanUkuran(int mb) {
    return 'sekitar $mb MB/menit';
  }

  @override
  String get pesanIzinLayarDitolak =>
      'Izin perekaman layar diperlukan untuk mulai merekam.';

  @override
  String get pesanRuangKurang => 'Ruang penyimpanan tidak cukup untuk merekam.';

  @override
  String get pesanTerlaluSingkat =>
      'Rekaman terlalu singkat dan tidak disimpan.';

  @override
  String get pesanGagalMulai =>
      'Rekaman belum dapat dimulai. Silakan coba lagi.';

  @override
  String get pesanKualitasDisesuaikan =>
      'Kualitas disesuaikan dengan kemampuan perangkat.';

  @override
  String get pesanNotifikasiMati =>
      'Notifikasi tidak aktif. Untuk menghentikan rekaman, buka aplikasi ini.';

  @override
  String get pesanIzinMikrofon =>
      'Izin mikrofon diperlukan untuk merekam suara luar.';

  @override
  String get pesanIzinAudio =>
      'Izin audio diperlukan untuk merekam suara internal.';

  @override
  String get pesanGagalSimpanGaleri =>
      'Rekaman belum dapat disimpan ke galeri. Rekaman tetap aman di aplikasi.';

  @override
  String get pesanGagalHapus =>
      'Rekaman belum dapat dihapus. Silakan coba lagi.';

  @override
  String get pesanGagalBagikan =>
      'Rekaman belum dapat dibagikan. Silakan coba lagi.';

  @override
  String get pesanPengaturanGagalSimpan =>
      'Pengaturan belum dapat disimpan. Silakan coba lagi.';

  @override
  String get tidakDiketahui => 'Tidak diketahui';

  @override
  String get tabBeranda => 'Beranda';

  @override
  String get tabHasilRekaman => 'Hasil Rekaman';

  @override
  String get tabPengaturan => 'Pengaturan';

  @override
  String get snackDisimpan => 'Rekaman disimpan ke galeri.';

  @override
  String get snackDihapus => 'Rekaman dihapus.';

  @override
  String get sumberSuaraLabel => 'Sumber suara';

  @override
  String get kualitasRekaman => 'Kualitas rekaman';

  @override
  String get catatanPrivasi => 'Rekaman tetap di perangkat ini.';

  @override
  String get berandaSiap => 'Siap merekam';

  @override
  String get internalButuhAndroid10 =>
      'Suara internal memerlukan Android 10 ke atas.';

  @override
  String get gunakanSuaraInternal => 'Gunakan suara internal';

  @override
  String get mulaiRekam => 'Mulai Rekam';

  @override
  String get eyebrowPerekamanLayar => 'PEREKAMAN LAYAR';

  @override
  String get hitungMundurJudul => 'Hitung mundur';

  @override
  String get mulaiDalam => 'MULAI DALAM';

  @override
  String mulaiDalamAngka(int angka) {
    return 'Mulai dalam $angka';
  }

  @override
  String get perekamanSegeraMulai => 'Perekaman akan segera dimulai.';

  @override
  String get sedangMerekamJudul => 'Sedang Merekam';

  @override
  String get dijeda => 'Dijeda';

  @override
  String get merekam => 'Merekam';

  @override
  String get sumberTidakDapatDiubah =>
      'Sumber suara tidak dapat diubah selama perekaman.';

  @override
  String durasiRekamanLabel(String durasi) {
    return 'Durasi rekaman $durasi';
  }

  @override
  String get durasiBerhenti => 'Durasi berhenti selama rekaman dijeda.';

  @override
  String get durasiRekaman => 'Durasi rekaman';

  @override
  String get lanjut => 'Lanjut';

  @override
  String get jeda => 'Jeda';

  @override
  String get berhenti => 'Berhenti';

  @override
  String get eyebrowPenyimpananLokal => 'PENYIMPANAN LOKAL';

  @override
  String get hasilRekamanJudul => 'Hasil Rekaman';

  @override
  String jumlahRekamanDiAplikasi(int n) {
    return '$n rekaman di aplikasi';
  }

  @override
  String get tidakDapatMemuat => 'Tidak dapat memuat';

  @override
  String get dataRekamanGagalDimuat =>
      'Data rekaman belum dapat dimuat. Silakan coba lagi.';

  @override
  String get cobaLagi => 'Coba Lagi';

  @override
  String get keBeranda => 'Ke Beranda';

  @override
  String get belumAdaRekamanJudul => 'Belum ada rekaman';

  @override
  String get belumAdaRekamanPesan =>
      'Belum ada rekaman. Mulai merekam dari Beranda.';

  @override
  String get catatanHasil =>
      'Rekaman di sini belum ada di galeri dan akan hilang bila aplikasi dihapus atau datanya dibersihkan.';

  @override
  String get rusak => 'Rusak';

  @override
  String get hapusRekamanJudul => 'Hapus rekaman ini?';

  @override
  String get hapusRekamanIsi =>
      'Rekaman yang dihapus tidak dapat dikembalikan.';

  @override
  String get batal => 'Batal';

  @override
  String get hapus => 'Hapus';

  @override
  String get rekamanTidakDitemukanJudul => 'Rekaman Tidak Ditemukan';

  @override
  String get pratinjauRekamanJudul => 'Pratinjau Rekaman';

  @override
  String get rekamanDihentikanRuang =>
      'Rekaman dihentikan karena ruang penyimpanan hampir penuh.';

  @override
  String get menyimpan => 'Menyimpan…';

  @override
  String get simpanKeGaleri => 'Simpan ke Galeri';

  @override
  String get bagikan => 'Bagikan';

  @override
  String get rekamanRusakJudul => 'Rekaman Rusak';

  @override
  String get rekamanTidakDapatDiputar => 'Rekaman ini tidak dapat diputar.';

  @override
  String get belumDisimpan => 'Belum disimpan';

  @override
  String get durasiLabel => 'Durasi';

  @override
  String get ukuranLabel => 'Ukuran';

  @override
  String get kualitasLabel => 'Kualitas';

  @override
  String get rekamanTidakDitemukanPesan =>
      'Rekaman tidak ditemukan. Mungkin sudah disimpan atau dihapus.';

  @override
  String get kembaliKeHasil => 'Kembali ke Hasil Rekaman';

  @override
  String get putar => 'Putar';

  @override
  String get posisiVideo => 'Posisi video';

  @override
  String get eyebrowPreferensi => 'PREFERENSI REKAMAN';

  @override
  String get pengaturanJudul => 'Pengaturan';

  @override
  String get pengaturanKeterangan =>
      'Perubahan tersimpan otomatis dan berlaku untuk rekaman berikutnya.';

  @override
  String get ukuranBergantung =>
      'Ukuran sebenarnya bergantung pada isi rekaman.';

  @override
  String get hitungMundurKartuJudul => 'Hitung mundur 3 detik';

  @override
  String get hitungMundurKartuKet => 'Sebelum perekaman dimulai.';

  @override
  String get tentangTautanJudul => 'Tentang dan Catatan';

  @override
  String get tentangTautanKet => 'Versi, privasi, dan batasan perekaman';

  @override
  String get bahasaJudul => 'Bahasa';

  @override
  String get bahasaIndonesiaNama => 'Bahasa Indonesia';

  @override
  String get bahasaIndonesiaKet => 'Tampilan aplikasi dalam bahasa Indonesia.';

  @override
  String get bahasaInggrisNama => 'English';

  @override
  String get bahasaInggrisKet => 'Tampilan aplikasi dalam bahasa Inggris.';

  @override
  String get tentangPrivasiJudul => 'Privasi perangkat';

  @override
  String get tentangPrivasiIsi =>
      'Aplikasi ini tidak memakai akun, tidak terhubung ke internet, dan tidak mengirim data apa pun.';

  @override
  String get tentangCatatanJudul => 'Catatan pemakaian';

  @override
  String get tentangCatatan1 =>
      'Suara internal hanya dapat direkam di Android 10 ke atas dan dapat diblokir oleh sebagian aplikasi.';

  @override
  String get tentangCatatan2 =>
      'Suara internal dapat tidak terekam bila memakai headset Bluetooth tertentu.';

  @override
  String get tentangCatatan3 =>
      'Konten yang dilindungi aplikasi lain (misalnya layar perbankan atau layanan tontonan berbayar) dapat terekam sebagai layar hitam.';

  @override
  String get tentangCatatan4 =>
      'Rekaman yang belum disimpan ke galeri ikut hilang bila aplikasi dihapus.';

  @override
  String versiAplikasi(String versi) {
    return 'Versi $versi';
  }

  @override
  String get notifSaluran => 'Perekaman layar';

  @override
  String get notifMerekam => 'Sedang merekam';

  @override
  String get notifDijeda => 'Rekaman dijeda';

  @override
  String get kembali => 'Kembali';

  @override
  String get statusRuangKurang => 'Ruang penyimpanan kurang';
}

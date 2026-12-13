import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In id, this message translates to:
  /// **'ForYou Recorder'**
  String get appTitle;

  /// No description provided for @sumberSuaraInternal.
  ///
  /// In id, this message translates to:
  /// **'Suara internal'**
  String get sumberSuaraInternal;

  /// No description provided for @sumberSuaraInternalKet.
  ///
  /// In id, this message translates to:
  /// **'Sebagian aplikasi memblokir perekaman suara internal.'**
  String get sumberSuaraInternalKet;

  /// No description provided for @sumberMikrofon.
  ///
  /// In id, this message translates to:
  /// **'Mikrofon'**
  String get sumberMikrofon;

  /// No description provided for @sumberMikrofonKet.
  ///
  /// In id, this message translates to:
  /// **'Suara dari sekitar perangkat.'**
  String get sumberMikrofonKet;

  /// No description provided for @sumberTanpaSuara.
  ///
  /// In id, this message translates to:
  /// **'Tanpa suara'**
  String get sumberTanpaSuara;

  /// No description provided for @sumberTanpaSuaraKet.
  ///
  /// In id, this message translates to:
  /// **'Rekam layar tanpa audio.'**
  String get sumberTanpaSuaraKet;

  /// No description provided for @presetHemat.
  ///
  /// In id, this message translates to:
  /// **'Hemat'**
  String get presetHemat;

  /// No description provided for @presetStandar.
  ///
  /// In id, this message translates to:
  /// **'Standar'**
  String get presetStandar;

  /// No description provided for @presetTinggi.
  ///
  /// In id, this message translates to:
  /// **'Tinggi'**
  String get presetTinggi;

  /// No description provided for @presetPerkiraanUkuran.
  ///
  /// In id, this message translates to:
  /// **'sekitar {mb} MB/menit'**
  String presetPerkiraanUkuran(int mb);

  /// No description provided for @pesanIzinLayarDitolak.
  ///
  /// In id, this message translates to:
  /// **'Izin perekaman layar diperlukan untuk mulai merekam.'**
  String get pesanIzinLayarDitolak;

  /// No description provided for @pesanRuangKurang.
  ///
  /// In id, this message translates to:
  /// **'Ruang penyimpanan tidak cukup untuk merekam.'**
  String get pesanRuangKurang;

  /// No description provided for @pesanTerlaluSingkat.
  ///
  /// In id, this message translates to:
  /// **'Rekaman terlalu singkat dan tidak disimpan.'**
  String get pesanTerlaluSingkat;

  /// No description provided for @pesanGagalMulai.
  ///
  /// In id, this message translates to:
  /// **'Rekaman belum dapat dimulai. Silakan coba lagi.'**
  String get pesanGagalMulai;

  /// No description provided for @pesanKualitasDisesuaikan.
  ///
  /// In id, this message translates to:
  /// **'Kualitas disesuaikan dengan kemampuan perangkat.'**
  String get pesanKualitasDisesuaikan;

  /// No description provided for @pesanNotifikasiMati.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi tidak aktif. Untuk menghentikan rekaman, buka aplikasi ini.'**
  String get pesanNotifikasiMati;

  /// No description provided for @pesanIzinMikrofon.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon diperlukan untuk merekam suara luar.'**
  String get pesanIzinMikrofon;

  /// No description provided for @pesanIzinAudio.
  ///
  /// In id, this message translates to:
  /// **'Izin audio diperlukan untuk merekam suara internal.'**
  String get pesanIzinAudio;

  /// No description provided for @pesanGagalSimpanGaleri.
  ///
  /// In id, this message translates to:
  /// **'Rekaman belum dapat disimpan ke galeri. Rekaman tetap aman di aplikasi.'**
  String get pesanGagalSimpanGaleri;

  /// No description provided for @pesanGagalHapus.
  ///
  /// In id, this message translates to:
  /// **'Rekaman belum dapat dihapus. Silakan coba lagi.'**
  String get pesanGagalHapus;

  /// No description provided for @pesanGagalBagikan.
  ///
  /// In id, this message translates to:
  /// **'Rekaman belum dapat dibagikan. Silakan coba lagi.'**
  String get pesanGagalBagikan;

  /// No description provided for @pesanPengaturanGagalSimpan.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan belum dapat disimpan. Silakan coba lagi.'**
  String get pesanPengaturanGagalSimpan;

  /// No description provided for @tidakDiketahui.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get tidakDiketahui;

  /// No description provided for @tabBeranda.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get tabBeranda;

  /// No description provided for @tabHasilRekaman.
  ///
  /// In id, this message translates to:
  /// **'Hasil Rekaman'**
  String get tabHasilRekaman;

  /// No description provided for @tabPengaturan.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get tabPengaturan;

  /// No description provided for @snackDisimpan.
  ///
  /// In id, this message translates to:
  /// **'Rekaman disimpan ke galeri.'**
  String get snackDisimpan;

  /// No description provided for @snackDihapus.
  ///
  /// In id, this message translates to:
  /// **'Rekaman dihapus.'**
  String get snackDihapus;

  /// No description provided for @sumberSuaraLabel.
  ///
  /// In id, this message translates to:
  /// **'Sumber suara'**
  String get sumberSuaraLabel;

  /// No description provided for @kualitasRekaman.
  ///
  /// In id, this message translates to:
  /// **'Kualitas rekaman'**
  String get kualitasRekaman;

  /// No description provided for @catatanPrivasi.
  ///
  /// In id, this message translates to:
  /// **'Rekaman tetap di perangkat ini.'**
  String get catatanPrivasi;

  /// No description provided for @berandaSiap.
  ///
  /// In id, this message translates to:
  /// **'Siap merekam'**
  String get berandaSiap;

  /// No description provided for @internalButuhAndroid10.
  ///
  /// In id, this message translates to:
  /// **'Suara internal memerlukan Android 10 ke atas.'**
  String get internalButuhAndroid10;

  /// No description provided for @gunakanSuaraInternal.
  ///
  /// In id, this message translates to:
  /// **'Gunakan suara internal'**
  String get gunakanSuaraInternal;

  /// No description provided for @mulaiRekam.
  ///
  /// In id, this message translates to:
  /// **'Mulai Rekam'**
  String get mulaiRekam;

  /// No description provided for @eyebrowPerekamanLayar.
  ///
  /// In id, this message translates to:
  /// **'PEREKAMAN LAYAR'**
  String get eyebrowPerekamanLayar;

  /// No description provided for @hitungMundurJudul.
  ///
  /// In id, this message translates to:
  /// **'Hitung mundur'**
  String get hitungMundurJudul;

  /// No description provided for @mulaiDalam.
  ///
  /// In id, this message translates to:
  /// **'MULAI DALAM'**
  String get mulaiDalam;

  /// No description provided for @mulaiDalamAngka.
  ///
  /// In id, this message translates to:
  /// **'Mulai dalam {angka}'**
  String mulaiDalamAngka(int angka);

  /// No description provided for @perekamanSegeraMulai.
  ///
  /// In id, this message translates to:
  /// **'Perekaman akan segera dimulai.'**
  String get perekamanSegeraMulai;

  /// No description provided for @sedangMerekamJudul.
  ///
  /// In id, this message translates to:
  /// **'Sedang Merekam'**
  String get sedangMerekamJudul;

  /// No description provided for @dijeda.
  ///
  /// In id, this message translates to:
  /// **'Dijeda'**
  String get dijeda;

  /// No description provided for @merekam.
  ///
  /// In id, this message translates to:
  /// **'Merekam'**
  String get merekam;

  /// No description provided for @sumberTidakDapatDiubah.
  ///
  /// In id, this message translates to:
  /// **'Sumber suara tidak dapat diubah selama perekaman.'**
  String get sumberTidakDapatDiubah;

  /// No description provided for @durasiRekamanLabel.
  ///
  /// In id, this message translates to:
  /// **'Durasi rekaman {durasi}'**
  String durasiRekamanLabel(String durasi);

  /// No description provided for @durasiBerhenti.
  ///
  /// In id, this message translates to:
  /// **'Durasi berhenti selama rekaman dijeda.'**
  String get durasiBerhenti;

  /// No description provided for @durasiRekaman.
  ///
  /// In id, this message translates to:
  /// **'Durasi rekaman'**
  String get durasiRekaman;

  /// No description provided for @lanjut.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get lanjut;

  /// No description provided for @jeda.
  ///
  /// In id, this message translates to:
  /// **'Jeda'**
  String get jeda;

  /// No description provided for @berhenti.
  ///
  /// In id, this message translates to:
  /// **'Berhenti'**
  String get berhenti;

  /// No description provided for @eyebrowPenyimpananLokal.
  ///
  /// In id, this message translates to:
  /// **'PENYIMPANAN LOKAL'**
  String get eyebrowPenyimpananLokal;

  /// No description provided for @hasilRekamanJudul.
  ///
  /// In id, this message translates to:
  /// **'Hasil Rekaman'**
  String get hasilRekamanJudul;

  /// No description provided for @jumlahRekamanDiAplikasi.
  ///
  /// In id, this message translates to:
  /// **'{n} rekaman di aplikasi'**
  String jumlahRekamanDiAplikasi(int n);

  /// No description provided for @tidakDapatMemuat.
  ///
  /// In id, this message translates to:
  /// **'Tidak dapat memuat'**
  String get tidakDapatMemuat;

  /// No description provided for @dataRekamanGagalDimuat.
  ///
  /// In id, this message translates to:
  /// **'Data rekaman belum dapat dimuat. Silakan coba lagi.'**
  String get dataRekamanGagalDimuat;

  /// No description provided for @cobaLagi.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get cobaLagi;

  /// No description provided for @keBeranda.
  ///
  /// In id, this message translates to:
  /// **'Ke Beranda'**
  String get keBeranda;

  /// No description provided for @belumAdaRekamanJudul.
  ///
  /// In id, this message translates to:
  /// **'Belum ada rekaman'**
  String get belumAdaRekamanJudul;

  /// No description provided for @belumAdaRekamanPesan.
  ///
  /// In id, this message translates to:
  /// **'Belum ada rekaman. Mulai merekam dari Beranda.'**
  String get belumAdaRekamanPesan;

  /// No description provided for @catatanHasil.
  ///
  /// In id, this message translates to:
  /// **'Rekaman di sini belum ada di galeri dan akan hilang bila aplikasi dihapus atau datanya dibersihkan.'**
  String get catatanHasil;

  /// No description provided for @rusak.
  ///
  /// In id, this message translates to:
  /// **'Rusak'**
  String get rusak;

  /// No description provided for @hapusRekamanJudul.
  ///
  /// In id, this message translates to:
  /// **'Hapus rekaman ini?'**
  String get hapusRekamanJudul;

  /// No description provided for @hapusRekamanIsi.
  ///
  /// In id, this message translates to:
  /// **'Rekaman yang dihapus tidak dapat dikembalikan.'**
  String get hapusRekamanIsi;

  /// No description provided for @batal.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get batal;

  /// No description provided for @hapus.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get hapus;

  /// No description provided for @rekamanTidakDitemukanJudul.
  ///
  /// In id, this message translates to:
  /// **'Rekaman Tidak Ditemukan'**
  String get rekamanTidakDitemukanJudul;

  /// No description provided for @pratinjauRekamanJudul.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau Rekaman'**
  String get pratinjauRekamanJudul;

  /// No description provided for @rekamanDihentikanRuang.
  ///
  /// In id, this message translates to:
  /// **'Rekaman dihentikan karena ruang penyimpanan hampir penuh.'**
  String get rekamanDihentikanRuang;

  /// No description provided for @menyimpan.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan…'**
  String get menyimpan;

  /// No description provided for @simpanKeGaleri.
  ///
  /// In id, this message translates to:
  /// **'Simpan ke Galeri'**
  String get simpanKeGaleri;

  /// No description provided for @bagikan.
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get bagikan;

  /// No description provided for @rekamanRusakJudul.
  ///
  /// In id, this message translates to:
  /// **'Rekaman Rusak'**
  String get rekamanRusakJudul;

  /// No description provided for @rekamanTidakDapatDiputar.
  ///
  /// In id, this message translates to:
  /// **'Rekaman ini tidak dapat diputar.'**
  String get rekamanTidakDapatDiputar;

  /// No description provided for @belumDisimpan.
  ///
  /// In id, this message translates to:
  /// **'Belum disimpan'**
  String get belumDisimpan;

  /// No description provided for @durasiLabel.
  ///
  /// In id, this message translates to:
  /// **'Durasi'**
  String get durasiLabel;

  /// No description provided for @ukuranLabel.
  ///
  /// In id, this message translates to:
  /// **'Ukuran'**
  String get ukuranLabel;

  /// No description provided for @kualitasLabel.
  ///
  /// In id, this message translates to:
  /// **'Kualitas'**
  String get kualitasLabel;

  /// No description provided for @rekamanTidakDitemukanPesan.
  ///
  /// In id, this message translates to:
  /// **'Rekaman tidak ditemukan. Mungkin sudah disimpan atau dihapus.'**
  String get rekamanTidakDitemukanPesan;

  /// No description provided for @kembaliKeHasil.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke Hasil Rekaman'**
  String get kembaliKeHasil;

  /// No description provided for @putar.
  ///
  /// In id, this message translates to:
  /// **'Putar'**
  String get putar;

  /// No description provided for @posisiVideo.
  ///
  /// In id, this message translates to:
  /// **'Posisi video'**
  String get posisiVideo;

  /// No description provided for @eyebrowPreferensi.
  ///
  /// In id, this message translates to:
  /// **'PREFERENSI REKAMAN'**
  String get eyebrowPreferensi;

  /// No description provided for @pengaturanJudul.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get pengaturanJudul;

  /// No description provided for @pengaturanKeterangan.
  ///
  /// In id, this message translates to:
  /// **'Perubahan tersimpan otomatis dan berlaku untuk rekaman berikutnya.'**
  String get pengaturanKeterangan;

  /// No description provided for @ukuranBergantung.
  ///
  /// In id, this message translates to:
  /// **'Ukuran sebenarnya bergantung pada isi rekaman.'**
  String get ukuranBergantung;

  /// No description provided for @hitungMundurKartuJudul.
  ///
  /// In id, this message translates to:
  /// **'Hitung mundur 3 detik'**
  String get hitungMundurKartuJudul;

  /// No description provided for @hitungMundurKartuKet.
  ///
  /// In id, this message translates to:
  /// **'Sebelum perekaman dimulai.'**
  String get hitungMundurKartuKet;

  /// No description provided for @tentangTautanJudul.
  ///
  /// In id, this message translates to:
  /// **'Tentang dan Catatan'**
  String get tentangTautanJudul;

  /// No description provided for @tentangTautanKet.
  ///
  /// In id, this message translates to:
  /// **'Versi, privasi, dan batasan perekaman'**
  String get tentangTautanKet;

  /// No description provided for @bahasaJudul.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get bahasaJudul;

  /// No description provided for @bahasaIndonesiaNama.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Indonesia'**
  String get bahasaIndonesiaNama;

  /// No description provided for @bahasaIndonesiaKet.
  ///
  /// In id, this message translates to:
  /// **'Tampilan aplikasi dalam bahasa Indonesia.'**
  String get bahasaIndonesiaKet;

  /// No description provided for @bahasaInggrisNama.
  ///
  /// In id, this message translates to:
  /// **'English'**
  String get bahasaInggrisNama;

  /// No description provided for @bahasaInggrisKet.
  ///
  /// In id, this message translates to:
  /// **'Tampilan aplikasi dalam bahasa Inggris.'**
  String get bahasaInggrisKet;

  /// No description provided for @tentangPrivasiJudul.
  ///
  /// In id, this message translates to:
  /// **'Privasi perangkat'**
  String get tentangPrivasiJudul;

  /// No description provided for @tentangPrivasiIsi.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi ini tidak memakai akun, tidak terhubung ke internet, dan tidak mengirim data apa pun.'**
  String get tentangPrivasiIsi;

  /// No description provided for @tentangCatatanJudul.
  ///
  /// In id, this message translates to:
  /// **'Catatan pemakaian'**
  String get tentangCatatanJudul;

  /// No description provided for @tentangCatatan1.
  ///
  /// In id, this message translates to:
  /// **'Suara internal hanya dapat direkam di Android 10 ke atas dan dapat diblokir oleh sebagian aplikasi.'**
  String get tentangCatatan1;

  /// No description provided for @tentangCatatan2.
  ///
  /// In id, this message translates to:
  /// **'Suara internal dapat tidak terekam bila memakai headset Bluetooth tertentu.'**
  String get tentangCatatan2;

  /// No description provided for @tentangCatatan3.
  ///
  /// In id, this message translates to:
  /// **'Konten yang dilindungi aplikasi lain (misalnya layar perbankan atau layanan tontonan berbayar) dapat terekam sebagai layar hitam.'**
  String get tentangCatatan3;

  /// No description provided for @tentangCatatan4.
  ///
  /// In id, this message translates to:
  /// **'Rekaman yang belum disimpan ke galeri ikut hilang bila aplikasi dihapus.'**
  String get tentangCatatan4;

  /// No description provided for @versiAplikasi.
  ///
  /// In id, this message translates to:
  /// **'Versi {versi}'**
  String versiAplikasi(String versi);

  /// No description provided for @notifSaluran.
  ///
  /// In id, this message translates to:
  /// **'Perekaman layar'**
  String get notifSaluran;

  /// No description provided for @notifMerekam.
  ///
  /// In id, this message translates to:
  /// **'Sedang merekam'**
  String get notifMerekam;

  /// No description provided for @notifDijeda.
  ///
  /// In id, this message translates to:
  /// **'Rekaman dijeda'**
  String get notifDijeda;

  /// No description provided for @kembali.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get kembali;

  /// No description provided for @statusRuangKurang.
  ///
  /// In id, this message translates to:
  /// **'Ruang penyimpanan kurang'**
  String get statusRuangKurang;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

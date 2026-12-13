// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ForYou Recorder';

  @override
  String get sumberSuaraInternal => 'Internal audio';

  @override
  String get sumberSuaraInternalKet =>
      'Some apps block internal audio recording.';

  @override
  String get sumberMikrofon => 'Microphone';

  @override
  String get sumberMikrofonKet => 'Sound from around the device.';

  @override
  String get sumberTanpaSuara => 'No audio';

  @override
  String get sumberTanpaSuaraKet => 'Record the screen without audio.';

  @override
  String get presetHemat => 'Saver';

  @override
  String get presetStandar => 'Standard';

  @override
  String get presetTinggi => 'High';

  @override
  String presetPerkiraanUkuran(int mb) {
    return 'about $mb MB/min';
  }

  @override
  String get pesanIzinLayarDitolak =>
      'Screen recording permission is required to start recording.';

  @override
  String get pesanRuangKurang => 'There is not enough storage space to record.';

  @override
  String get pesanTerlaluSingkat =>
      'The recording is too short and was not saved.';

  @override
  String get pesanGagalMulai =>
      'Recording could not be started. Please try again.';

  @override
  String get pesanKualitasDisesuaikan =>
      'Quality was adjusted to match the device.';

  @override
  String get pesanNotifikasiMati =>
      'Notifications are off. To stop recording, open this app.';

  @override
  String get pesanIzinMikrofon =>
      'Microphone permission is required to record outside sound.';

  @override
  String get pesanIzinAudio =>
      'Audio permission is required to record internal audio.';

  @override
  String get pesanGagalSimpanGaleri =>
      'The recording could not be saved to the gallery. It remains safe in the app.';

  @override
  String get pesanGagalHapus =>
      'The recording could not be deleted. Please try again.';

  @override
  String get pesanGagalBagikan =>
      'The recording could not be shared. Please try again.';

  @override
  String get pesanPengaturanGagalSimpan =>
      'Settings could not be saved. Please try again.';

  @override
  String get tidakDiketahui => 'Unknown';

  @override
  String get tabBeranda => 'Home';

  @override
  String get tabHasilRekaman => 'Recordings';

  @override
  String get tabPengaturan => 'Settings';

  @override
  String get snackDisimpan => 'Recording saved to the gallery.';

  @override
  String get snackDihapus => 'Recording deleted.';

  @override
  String get sumberSuaraLabel => 'Audio source';

  @override
  String get kualitasRekaman => 'Recording quality';

  @override
  String get catatanPrivasi => 'Recordings stay on this device.';

  @override
  String get berandaSiap => 'Ready to record';

  @override
  String get internalButuhAndroid10 =>
      'Internal audio requires Android 10 or later.';

  @override
  String get gunakanSuaraInternal => 'Use internal audio';

  @override
  String get mulaiRekam => 'Start Recording';

  @override
  String get eyebrowPerekamanLayar => 'SCREEN RECORDING';

  @override
  String get hitungMundurJudul => 'Countdown';

  @override
  String get mulaiDalam => 'STARTING IN';

  @override
  String mulaiDalamAngka(int angka) {
    return 'Starting in $angka';
  }

  @override
  String get perekamanSegeraMulai => 'Recording will start shortly.';

  @override
  String get sedangMerekamJudul => 'Recording';

  @override
  String get dijeda => 'Paused';

  @override
  String get merekam => 'Recording';

  @override
  String get sumberTidakDapatDiubah =>
      'The audio source cannot be changed while recording.';

  @override
  String durasiRekamanLabel(String durasi) {
    return 'Recording duration $durasi';
  }

  @override
  String get durasiBerhenti => 'The timer stops while the recording is paused.';

  @override
  String get durasiRekaman => 'Recording duration';

  @override
  String get lanjut => 'Resume';

  @override
  String get jeda => 'Pause';

  @override
  String get berhenti => 'Stop';

  @override
  String get eyebrowPenyimpananLokal => 'LOCAL STORAGE';

  @override
  String get hasilRekamanJudul => 'Recordings';

  @override
  String jumlahRekamanDiAplikasi(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n recordings in the app',
      one: '1 recording in the app',
    );
    return '$_temp0';
  }

  @override
  String get tidakDapatMemuat => 'Unable to load';

  @override
  String get dataRekamanGagalDimuat =>
      'Recording data could not be loaded. Please try again.';

  @override
  String get cobaLagi => 'Try Again';

  @override
  String get keBeranda => 'Go to Home';

  @override
  String get belumAdaRekamanJudul => 'No recordings yet';

  @override
  String get belumAdaRekamanPesan =>
      'No recordings yet. Start recording from Home.';

  @override
  String get catatanHasil =>
      'Recordings here are not in the gallery yet and will be lost if the app is uninstalled or its data is cleared.';

  @override
  String get rusak => 'Corrupted';

  @override
  String get hapusRekamanJudul => 'Delete this recording?';

  @override
  String get hapusRekamanIsi => 'A deleted recording cannot be recovered.';

  @override
  String get batal => 'Cancel';

  @override
  String get hapus => 'Delete';

  @override
  String get rekamanTidakDitemukanJudul => 'Recording Not Found';

  @override
  String get pratinjauRekamanJudul => 'Recording Preview';

  @override
  String get rekamanDihentikanRuang =>
      'Recording was stopped because storage space is almost full.';

  @override
  String get menyimpan => 'Saving…';

  @override
  String get simpanKeGaleri => 'Save to Gallery';

  @override
  String get bagikan => 'Share';

  @override
  String get rekamanRusakJudul => 'Corrupted Recording';

  @override
  String get rekamanTidakDapatDiputar => 'This recording cannot be played.';

  @override
  String get belumDisimpan => 'Not saved yet';

  @override
  String get durasiLabel => 'Duration';

  @override
  String get ukuranLabel => 'Size';

  @override
  String get kualitasLabel => 'Quality';

  @override
  String get rekamanTidakDitemukanPesan =>
      'The recording was not found. It may have been saved or deleted.';

  @override
  String get kembaliKeHasil => 'Back to Recordings';

  @override
  String get putar => 'Play';

  @override
  String get posisiVideo => 'Video position';

  @override
  String get eyebrowPreferensi => 'RECORDING PREFERENCES';

  @override
  String get pengaturanJudul => 'Settings';

  @override
  String get pengaturanKeterangan =>
      'Changes are saved automatically and apply to your next recording.';

  @override
  String get ukuranBergantung =>
      'The actual size depends on the content of the recording.';

  @override
  String get hitungMundurKartuJudul => '3-second countdown';

  @override
  String get hitungMundurKartuKet => 'Before recording starts.';

  @override
  String get tentangTautanJudul => 'About and Notes';

  @override
  String get tentangTautanKet => 'Version, privacy, and recording limits';

  @override
  String get bahasaJudul => 'Language';

  @override
  String get bahasaIndonesiaNama => 'Bahasa Indonesia';

  @override
  String get bahasaIndonesiaKet => 'The app is shown in Indonesian.';

  @override
  String get bahasaInggrisNama => 'English';

  @override
  String get bahasaInggrisKet => 'The app is shown in English.';

  @override
  String get tentangPrivasiJudul => 'Device privacy';

  @override
  String get tentangPrivasiIsi =>
      'This app uses no account, does not connect to the internet, and does not send any data.';

  @override
  String get tentangCatatanJudul => 'Usage notes';

  @override
  String get tentangCatatan1 =>
      'Internal audio can only be recorded on Android 10 or later, and some apps may block it.';

  @override
  String get tentangCatatan2 =>
      'Internal audio may not be recorded when certain Bluetooth headsets are used.';

  @override
  String get tentangCatatan3 =>
      'Content protected by other apps (for example banking screens or paid streaming services) may be recorded as a black screen.';

  @override
  String get tentangCatatan4 =>
      'Recordings that are not saved to the gallery are also lost when the app is uninstalled.';

  @override
  String versiAplikasi(String versi) {
    return 'Version $versi';
  }

  @override
  String get notifSaluran => 'Screen recording';

  @override
  String get notifMerekam => 'Recording';

  @override
  String get notifDijeda => 'Recording paused';

  @override
  String get kembali => 'Back';

  @override
  String get statusRuangKurang => 'Storage space low';
}

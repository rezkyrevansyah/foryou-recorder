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
}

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
}

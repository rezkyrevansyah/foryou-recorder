import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';
import 'app_localizations.dart';

/// Teks tampilan untuk enum model. Model tetap bebas dari bahasa.
extension SumberSuaraTeks on SumberSuara {
  String judul(AppLocalizations t) => switch (this) {
    SumberSuara.suaraInternal => t.sumberSuaraInternal,
    SumberSuara.mikrofon => t.sumberMikrofon,
    SumberSuara.tanpaSuara => t.sumberTanpaSuara,
  };

  String keterangan(AppLocalizations t) => switch (this) {
    SumberSuara.suaraInternal => t.sumberSuaraInternalKet,
    SumberSuara.mikrofon => t.sumberMikrofonKet,
    SumberSuara.tanpaSuara => t.sumberTanpaSuaraKet,
  };
}

extension PresetKualitasTeks on PresetKualitas {
  String judul(AppLocalizations t) => switch (this) {
    PresetKualitas.hemat => t.presetHemat,
    PresetKualitas.standar => t.presetStandar,
    PresetKualitas.tinggi => t.presetTinggi,
  };

  String ringkas(AppLocalizations t) => '${judul(t)} · $rincian';

  String perkiraanUkuran(AppLocalizations t) =>
      t.presetPerkiraanUkuran(mbPerMenit);
}

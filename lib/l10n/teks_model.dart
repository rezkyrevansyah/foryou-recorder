import '../models/bahasa_aplikasi.dart';
import '../models/preset_kualitas.dart';
import '../recorder/perekam_platform.dart';
import '../recorder/pratinjau_controller.dart';
import '../recorder/perekam_controller.dart';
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

extension PesanPerekamTeks on PesanPerekam {
  String teks(AppLocalizations t) => switch (this) {
    PesanPerekam.izinLayarDitolak => t.pesanIzinLayarDitolak,
    PesanPerekam.ruangKurang => t.pesanRuangKurang,
    PesanPerekam.terlaluSingkat => t.pesanTerlaluSingkat,
    PesanPerekam.gagalMulai => t.pesanGagalMulai,
    PesanPerekam.kualitasDisesuaikan => t.pesanKualitasDisesuaikan,
    PesanPerekam.notifikasiMati => t.pesanNotifikasiMati,
    PesanPerekam.izinMikrofonDitolak => t.pesanIzinMikrofon,
    PesanPerekam.izinAudioDitolak => t.pesanIzinAudio,
  };
}

extension GalatPratinjauTeks on GalatPratinjau {
  String teks(AppLocalizations t) => switch (this) {
    GalatPratinjau.gagalSimpan => t.pesanGagalSimpanGaleri,
    GalatPratinjau.gagalHapus => t.pesanGagalHapus,
    GalatPratinjau.gagalBagikan => t.pesanGagalBagikan,
  };
}

extension BahasaAplikasiTeks on BahasaAplikasi {
  /// Nama bahasa selalu dalam bahasanya sendiri agar mudah dikenali.
  String nama(AppLocalizations t) => switch (this) {
    BahasaAplikasi.indonesia => t.bahasaIndonesiaNama,
    BahasaAplikasi.inggris => t.bahasaInggrisNama,
  };

  String keterangan(AppLocalizations t) => switch (this) {
    BahasaAplikasi.indonesia => t.bahasaIndonesiaKet,
    BahasaAplikasi.inggris => t.bahasaInggrisKet,
  };
}

/// Teks notifikasi perekaman dalam bahasa yang sedang dipilih.
TeksNotifikasi teksNotifikasi(AppLocalizations t) => TeksNotifikasi(
  saluran: t.notifSaluran,
  merekam: t.notifMerekam,
  dijeda: t.notifDijeda,
  jeda: t.jeda,
  lanjut: t.lanjut,
  berhenti: t.berhenti,
  ruangPenuh: t.rekamanDihentikanRuang,
);

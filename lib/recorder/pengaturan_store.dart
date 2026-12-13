import 'package:shared_preferences/shared_preferences.dart';

import '../models/bahasa_aplikasi.dart';
import '../models/pengaturan.dart';
import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';

/// Penyimpanan pengaturan di ponsel. Dipisah dari controller agar mudah diganti saat pengujian.
abstract interface class PengaturanStore {
  /// Nilai yang belum pernah disimpan atau tidak dikenal kembali ke bawaan.
  Future<Pengaturan> baca();

  Future<void> tulis(Pengaturan pengaturan);
}

/// Memakai SharedPreferences Android. Tidak memerlukan izin apa pun dan datanya tidak keluar dari ponsel.
class PengaturanStorePrefs implements PengaturanStore {
  PengaturanStorePrefs([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const _kunciKualitas = 'kualitas';
  static const _kunciHitungMundur = 'hitung_mundur';
  static const _kunciSumber = 'sumber_suara';
  static const _kunciBahasa = 'bahasa';

  @override
  Future<Pengaturan> baca() async {
    const bawaan = Pengaturan();
    final kualitas = await _prefs.getString(_kunciKualitas);
    final hitung = await _prefs.getBool(_kunciHitungMundur);
    final sumber = await _prefs.getString(_kunciSumber);
    final bahasa = await _prefs.getString(_kunciBahasa);
    return Pengaturan(
      preset: PresetKualitas.values.asNameMap()[kualitas] ?? bawaan.preset,
      hitungMundur: hitung ?? bawaan.hitungMundur,
      sumber: SumberSuara.values.asNameMap()[sumber] ?? bawaan.sumber,
      bahasa: BahasaAplikasi.values.asNameMap()[bahasa] ?? bawaan.bahasa,
    );
  }

  @override
  Future<void> tulis(Pengaturan pengaturan) async {
    await _prefs.setString(_kunciKualitas, pengaturan.preset.name);
    await _prefs.setBool(_kunciHitungMundur, pengaturan.hitungMundur);
    await _prefs.setString(_kunciSumber, pengaturan.sumber.name);
    await _prefs.setString(_kunciBahasa, pengaturan.bahasa.name);
  }
}

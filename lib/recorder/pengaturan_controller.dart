import 'package:flutter/foundation.dart';

import '../models/bahasa_aplikasi.dart';
import '../models/pengaturan.dart';
import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';
import 'pengaturan_store.dart';

/// Menyimpan perubahan pengaturan begitu dipilih (PRD F06). Nilai baru dipakai
/// hanya bila berhasil ditulis, sehingga layar tidak pernah menampilkan pilihan
/// yang gagal tersimpan.
class PengaturanController extends ChangeNotifier {
  PengaturanController(this._store);

  final PengaturanStore _store;

  Pengaturan nilai = const Pengaturan();

  /// True setelah penulisan terakhir gagal. Dihapus oleh perubahan berikutnya yang berhasil.
  bool gagalSimpan = false;

  bool _dibuang = false;

  PresetKualitas get preset => nilai.preset;
  bool get hitungMundur => nilai.hitungMundur;
  SumberSuara get sumber => nilai.sumber;
  BahasaAplikasi get bahasa => nilai.bahasa;

  /// Bila pembacaan gagal, aplikasi tetap berjalan dengan nilai bawaan.
  Future<void> muat() async {
    try {
      nilai = await _store.baca();
    } on Object {
      nilai = const Pengaturan();
    }
    _beri();
  }

  Future<void> ubahPreset(PresetKualitas baru) =>
      _ubah((n) => n.salin(preset: baru), laporkanGagal: true);

  Future<void> ubahHitungMundur(bool aktif) =>
      _ubah((n) => n.salin(hitungMundur: aktif), laporkanGagal: true);

  Future<void> ubahBahasa(BahasaAplikasi baru) =>
      _ubah((n) => n.salin(bahasa: baru), laporkanGagal: true);

  /// Sumber suara diingat diam-diam. Kegagalannya tidak mengganggu Beranda, jadi tanpa pesan.
  Future<void> ingatSumber(SumberSuara baru) =>
      _ubah((n) => n.salin(sumber: baru), laporkanGagal: false);

  // Penulisan berjalan satu per satu. Tanpa antrean, dua perubahan yang tumpang tindih
  // bisa saling menimpa karena masing-masing menulis seluruh pengaturan.
  Future<void> _antrean = Future.value();

  Future<void> _ubah(
    Pengaturan Function(Pengaturan) ubah, {
    required bool laporkanGagal,
  }) {
    final giliran = _antrean.then((_) async {
      final calon = ubah(nilai);
      if (calon == nilai) return;
      try {
        await _store.tulis(calon);
        nilai = calon;
        if (laporkanGagal) gagalSimpan = false;
      } on Object {
        if (laporkanGagal) gagalSimpan = true;
      }
      _beri();
    });
    _antrean = giliran;
    return giliran;
  }

  void _beri() {
    if (!_dibuang) notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }
}

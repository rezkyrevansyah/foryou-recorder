import 'package:flutter/foundation.dart';

import '../models/rekaman.dart';
import 'rekaman_repository.dart';

enum StatusDaftar { memuat, siap, gagal }

/// Daftar Hasil Rekaman (F04). Satu sumber untuk layar daftar dan lencana navigasi.
class DaftarRekamanController extends ChangeNotifier {
  DaftarRekamanController(this._repo);

  final RekamanRepository _repo;

  StatusDaftar status = StatusDaftar.memuat;
  List<Rekaman> rekaman = const [];
  int _giliran = 0;
  bool _dibuang = false;

  /// Rekaman `Belum Disimpan`. Yang `Rusak` tidak dihitung pada lencana.
  int get jumlahBelumDisimpan => rekaman.where((r) => !r.rusak).length;

  /// Memuat ulang. Daftar lama tetap tampil selama memuat, kecuali belum pernah berhasil dimuat.
  Future<void> muat() async {
    final saya = ++_giliran;
    if (status == StatusDaftar.gagal) {
      status = StatusDaftar.memuat;
      _beri();
    }
    try {
      final hasil = await _repo.daftar();
      if (saya != _giliran) return;
      rekaman = hasil;
      status = StatusDaftar.siap;
    } catch (_) {
      if (saya != _giliran) return;
      status = StatusDaftar.gagal;
    }
    _beri();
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

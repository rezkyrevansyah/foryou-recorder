import 'dart:async';

import 'package:foryou_recorder/models/pengaturan.dart';
import 'package:foryou_recorder/recorder/info_aplikasi.dart';
import 'package:foryou_recorder/recorder/pengaturan_store.dart';

/// Penyimpanan pengaturan di memori. Dapat dibuat gagal membaca atau menulis.
class FakeStore implements PengaturanStore {
  FakeStore([this.tersimpan = const Pengaturan()]);

  Pengaturan tersimpan;
  bool gagalBaca = false;
  bool gagalTulis = false;
  int jumlahTulis = 0;

  /// Bila diisi, tulis menunggu sampai selesai (untuk menguji penulisan yang tumpang tindih).
  Completer<void>? tahanTulis;

  @override
  Future<Pengaturan> baca() async {
    if (gagalBaca) throw StateError('baca gagal');
    return tersimpan;
  }

  @override
  Future<void> tulis(Pengaturan pengaturan) async {
    await tahanTulis?.future;
    if (gagalTulis) throw StateError('tulis gagal');
    jumlahTulis++;
    tersimpan = pengaturan;
  }
}

class FakeInfo implements InfoAplikasi {
  FakeInfo([this.nomor = '1.0.0']);

  final String? nomor;

  @override
  Future<String?> versi() async => nomor;
}

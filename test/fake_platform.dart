import 'dart:async';

import 'package:foryou_recorder/models/preset_kualitas.dart';
import 'package:foryou_recorder/models/sumber_suara.dart';
import 'package:foryou_recorder/recorder/perekam_platform.dart';

/// Platform palsu: mencatat panggilan dan membiarkan tes mengirim acara seperti layanan native.
class FakePlatform implements PerekamPlatform {
  FakePlatform({this.versi = 36, this.hasilSiap = const HasilSiap(ok: true)});

  int versi;
  HasilSiap hasilSiap;
  bool mulaiBerhasil = true;

  /// Ruang kosong yang dilaporkan, dalam byte. Bawaan: 10 GB.
  int? ruangBebas = 10 * 1024 * 1024 * 1024;

  /// Teks notifikasi yang dikirim pada `mulai` terakhir.
  TeksNotifikasi? teksNotifikasiTerakhir;

  /// Membuat saluran native melempar galat, seperti PlatformException di perangkat.
  bool lemparSiapkan = false;
  bool lemparAksi = false;

  /// Bila diisi, jeda, lanjut, dan berhenti menunggu sampai selesai (untuk menguji ketukan ganda).
  Completer<void>? tahanAksi;
  Map<String, Object?> statusAwal = const {'status': 'siap', 'durasiMs': 0};
  Map<String, Object?>? tertunda;
  final panggilan = <String>[];
  final _acara = StreamController<Map<String, Object?>>.broadcast();

  bool get acaraAdaPendengar => _acara.hasListener;

  void kirim(Map<String, Object?> e) => _acara.add(e);

  @override
  Stream<Map<String, Object?>> get acara => _acara.stream;

  @override
  Future<int> versiAndroid() async => versi;

  @override
  Future<int?> ruangKosong() async => ruangBebas;

  @override
  Future<HasilSiap> siapkan(SumberSuara sumber) async {
    panggilan.add('siapkan:${sumber.name}');
    if (lemparSiapkan) throw StateError('saluran native gagal');
    return hasilSiap;
  }

  @override
  Future<bool> mulai(PresetKualitas preset, TeksNotifikasi? teks) async {
    teksNotifikasiTerakhir = teks;
    panggilan.add('mulai:${preset.name}');
    return mulaiBerhasil;
  }

  @override
  Future<void> jeda() => _aksi('jeda');

  @override
  Future<void> lanjut() => _aksi('lanjut');

  @override
  Future<void> berhenti() => _aksi('berhenti');

  Future<void> _aksi(String nama) async {
    panggilan.add(nama);
    await tahanAksi?.future;
    if (lemparAksi) throw StateError('saluran native gagal');
  }

  @override
  Future<void> kePutuskanLatarBelakang() async =>
      panggilan.add('latarBelakang');

  @override
  Future<Map<String, Object?>> status() async => statusAwal;

  @override
  Future<Map<String, Object?>?> hasilTertunda() async => tertunda;
}

import 'dart:async';
import 'dart:typed_data';

import 'package:foryou_recorder/models/preset_kualitas.dart';
import 'package:foryou_recorder/models/rekaman.dart';
import 'package:foryou_recorder/models/sumber_suara.dart';
import 'package:foryou_recorder/recorder/rekaman_repository.dart';

Rekaman contohRekaman(
  String id, {
  bool rusak = false,
  int detik = 85,
  int ukuran = 84 * 1024 * 1024,
}) => Rekaman(
  id: id,
  nama: '$id.mp4',
  path: '/tmp/$id.mp4',
  ukuranBytes: ukuran,
  waktu: Rekaman.waktuDari('$id.mp4', 0),
  durasi: rusak ? null : Duration(seconds: detik),
  rusak: rusak,
  sumber: SumberSuara.suaraInternal,
  preset: PresetKualitas.standar,
);

/// Repository palsu di memori. Mencatat tindakan dan dapat dibuat gagal atau tertahan.
class FakeRepository implements RekamanRepository {
  FakeRepository([List<Rekaman>? awal]) : items = [...?awal];

  final List<Rekaman> items;
  final panggilan = <String>[];
  bool gagalDaftar = false;
  GalatRekaman? gagalSimpan;
  GalatRekaman? gagalHapus;
  GalatRekaman? gagalBagikan;

  /// Galat selain GalatRekaman, seperti yang bisa lolos dari kode native yang tidak terduga.
  Object? galatTakTerduga;

  /// Bila diisi, simpanKeGaleri menunggu sampai selesai (untuk menguji keadaan "Menyimpan").
  Completer<void>? tahanSimpan;

  @override
  Future<List<Rekaman>> daftar() async {
    panggilan.add('daftar');
    if (gagalDaftar) throw const GalatRekaman('gagal');
    return [...items];
  }

  @override
  Future<Rekaman?> detail(String id) async {
    if (galatTakTerduga != null) throw galatTakTerduga!;
    return items.where((r) => r.id == id).firstOrNull;
  }

  @override
  Future<Uint8List?> gambarMini(String id) async => null;

  @override
  Future<void> simpanKeGaleri(String id) async {
    panggilan.add('simpan:$id');
    if (galatTakTerduga != null) throw galatTakTerduga!;
    await tahanSimpan?.future;
    if (gagalSimpan != null) throw gagalSimpan!;
    items.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> hapus(String id) async {
    panggilan.add('hapus:$id');
    if (gagalHapus != null) throw gagalHapus!;
    items.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> bagikan(String id) async {
    panggilan.add('bagikan:$id');
    if (galatTakTerduga != null) throw galatTakTerduga!;
    if (gagalBagikan != null) throw gagalBagikan!;
  }
}

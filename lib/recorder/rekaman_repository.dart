import 'package:flutter/services.dart';

import '../models/rekaman.dart';

/// Kegagalan tindakan pada rekaman. Kode: `tidak_ditemukan`, `rusak`, atau `gagal`.
class GalatRekaman implements Exception {
  const GalatRekaman(this.kode, [this.pesan]);

  final String kode;
  final String? pesan;

  @override
  String toString() => 'GalatRekaman($kode, $pesan)';
}

/// Hanya gambar mini, untuk widget daftar yang tidak perlu tahu tindakan lain pada rekaman.
abstract interface class PenyediaGambarMini {
  Future<Uint8List?> gambarMini(String id);
}

/// Akses ke rekaman di penyimpanan aplikasi. Dipisah dari kode native agar layar dapat diuji.
abstract interface class RekamanRepository implements PenyediaGambarMini {
  /// Rekaman terbaru di atas.
  Future<List<Rekaman>> daftar();

  /// Null bila rekaman tidak ada lagi.
  Future<Rekaman?> detail(String id);

  @override
  Future<Uint8List?> gambarMini(String id);

  /// Memindahkan ke galeri. Bila gagal, rekaman tetap utuh di aplikasi.
  Future<void> simpanKeGaleri(String id);

  Future<void> hapus(String id);

  /// Membuka menu bagikan bawaan Android.
  Future<void> bagikan(String id);
}

class RekamanRepositoryChannel implements RekamanRepository {
  static const _saluran = MethodChannel('foryou/rekaman');
  final _gambar = <String, Future<Uint8List?>>{};

  Future<T?> _panggil<T>(String metode, [String? id]) async {
    try {
      return await _saluran.invokeMethod<T>(
        metode,
        id == null ? null : {'id': id},
      );
    } on PlatformException catch (e) {
      throw GalatRekaman(e.code, e.message);
    } on MissingPluginException {
      throw const GalatRekaman('gagal', 'Saluran native tidak tersedia');
    }
  }

  // Data dari native yang tidak lengkap dilaporkan sebagai galat biasa, bukan TypeError yang lolos.
  Rekaman _urai(Object? data) {
    try {
      return Rekaman.dariMap(data! as Map<Object?, Object?>);
    } on Object {
      throw const GalatRekaman('gagal', 'Data rekaman tidak terbaca');
    }
  }

  @override
  Future<List<Rekaman>> daftar() async {
    final data = await _panggil<List<Object?>>('daftar') ?? const [];
    return [for (final e in data) _urai(e)];
  }

  @override
  Future<Rekaman?> detail(String id) async {
    final data = await _panggil<Map<Object?, Object?>>('detail', id);
    return data == null ? null : _urai(data);
  }

  // Gambar mini dihitung sekali per rekaman. Kegagalan tidak disimpan agar bisa dicoba lagi.
  @override
  Future<Uint8List?> gambarMini(String id) => _gambar.putIfAbsent(
    id,
    () => _panggil<Uint8List>('gambarMini', id).catchError((Object _) {
      _gambar.removeWhere((kunci, _) => kunci == id);
      return null;
    }),
  );

  @override
  Future<void> simpanKeGaleri(String id) async {
    await _panggil<void>('simpanKeGaleri', id);
    _gambar.removeWhere((kunci, _) => kunci == id);
  }

  @override
  Future<void> hapus(String id) async {
    await _panggil<void>('hapus', id);
    _gambar.removeWhere((kunci, _) => kunci == id);
  }

  @override
  Future<void> bagikan(String id) => _panggil<void>('bagikan', id);
}

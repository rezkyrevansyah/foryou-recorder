import 'package:flutter/services.dart';

/// Keterangan aplikasi untuk layar Tentang. Dipisah agar nomor versi tidak ditulis ganda di kode.
abstract interface class InfoAplikasi {
  /// Nomor versi dari manifes aplikasi, misalnya `1.0.0`. Null bila tidak terbaca.
  Future<String?> versi();
}

class InfoAplikasiChannel implements InfoAplikasi {
  static const _saluran = MethodChannel('foryou/aplikasi');

  @override
  Future<String?> versi() async {
    try {
      return await _saluran.invokeMethod<String>('versi');
    } on PlatformException {
      return null;
    }
  }
}

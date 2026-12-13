import 'package:flutter/services.dart';

import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';

/// Hasil tahap siapkan: izin diminta dan persetujuan perekaman layar sudah didapat atau ditolak.
class HasilSiap {
  const HasilSiap({required this.ok, this.kode, this.notifikasiAktif = true});

  final bool ok;
  final String? kode;
  final bool notifikasiAktif;
}

/// Teks notifikasi perekaman. Dikirim ke layanan native saat perekaman dimulai
/// supaya notifikasi sesuai bahasa pilihan, tanpa terjemahan di sisi native.
class TeksNotifikasi {
  const TeksNotifikasi({
    required this.saluran,
    required this.merekam,
    required this.dijeda,
    required this.jeda,
    required this.lanjut,
    required this.berhenti,
    required this.ruangPenuh,
  });

  final String saluran;
  final String merekam;
  final String dijeda;
  final String jeda;
  final String lanjut;
  final String berhenti;
  final String ruangPenuh;

  Map<String, String> toMap() => {
    'saluran': saluran,
    'merekam': merekam,
    'dijeda': dijeda,
    'jeda': jeda,
    'lanjut': lanjut,
    'berhenti': berhenti,
    'ruangPenuh': ruangPenuh,
  };
}

/// Batas ke kode native. Dipisah agar logika perekaman bisa diuji tanpa perangkat.
abstract interface class PerekamPlatform {
  /// Acara dari layanan perekam: status, tik, selesai, terlalu_singkat, galat.
  Stream<Map<String, Object?>> get acara;

  Future<int> versiAndroid();

  /// Ruang kosong di penyimpanan rekaman dalam byte, atau null bila tidak dapat dibaca.
  Future<int?> ruangKosong();
  Future<HasilSiap> siapkan(SumberSuara sumber);
  Future<bool> mulai(PresetKualitas preset, TeksNotifikasi? teks);
  Future<void> jeda();
  Future<void> lanjut();
  Future<void> berhenti();
  Future<void> kePutuskanLatarBelakang();

  /// Keadaan layanan saat aplikasi dibuka: {status, durasiMs}.
  Future<Map<String, Object?>> status();

  /// Hasil rekaman yang selesai ketika aplikasi tidak mendengarkan, atau null.
  Future<Map<String, Object?>?> hasilTertunda();
}

class PerekamPlatformChannel implements PerekamPlatform {
  static const _metode = MethodChannel('foryou/perekam');
  static const _acara = EventChannel('foryou/perekam/acara');

  @override
  Stream<Map<String, Object?>> get acara => _acara.receiveBroadcastStream().map(
    (e) => Map<String, Object?>.from(e as Map),
  );

  @override
  Future<int> versiAndroid() async =>
      (await _metode.invokeMethod<int>('versiAndroid'))!;

  @override
  Future<int?> ruangKosong() => _metode.invokeMethod<int>('ruangKosong');

  @override
  Future<HasilSiap> siapkan(SumberSuara sumber) async {
    final r = await _metode.invokeMapMethod<String, Object?>('siapkan', {
      'sumber': sumber.name,
    });
    return HasilSiap(
      ok: r!['ok'] == true,
      kode: r['kode'] as String?,
      notifikasiAktif: r['notifikasiAktif'] != false,
    );
  }

  @override
  Future<bool> mulai(PresetKualitas preset, TeksNotifikasi? teks) async =>
      (await _metode.invokeMethod<bool>('mulai', {
        'preset': preset.name,
        'teks': teks?.toMap(),
      })) ==
      true;

  @override
  Future<void> jeda() => _metode.invokeMethod('jeda');

  @override
  Future<void> lanjut() => _metode.invokeMethod('lanjut');

  @override
  Future<void> berhenti() => _metode.invokeMethod('berhenti');

  @override
  Future<void> kePutuskanLatarBelakang() =>
      _metode.invokeMethod('kePutuskanLatarBelakang');

  @override
  Future<Map<String, Object?>> status() async =>
      (await _metode.invokeMapMethod<String, Object?>('status')) ?? const {};

  @override
  Future<Map<String, Object?>?> hasilTertunda() =>
      _metode.invokeMapMethod<String, Object?>('hasilTertunda');
}

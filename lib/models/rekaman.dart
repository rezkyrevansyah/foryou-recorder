import 'preset_kualitas.dart';
import 'sumber_suara.dart';

/// Rekaman yang ada di aplikasi: status `Belum Disimpan` bila dapat diputar, `Rusak` bila tidak (PRD Bagian 5).
class Rekaman {
  const Rekaman({
    required this.id,
    required this.nama,
    required this.path,
    required this.ukuranBytes,
    required this.waktu,
    required this.durasi,
    required this.rusak,
    this.sumber,
    this.preset,
  });

  final String id;
  final String nama;
  final String path;
  final int ukuranBytes;

  /// Waktu mulai dalam WIB, dari nama berkas.
  final DateTime waktu;

  /// Null bila berkas rusak dan durasinya tidak dapat dibaca.
  final Duration? durasi;
  final bool rusak;
  final SumberSuara? sumber;
  final PresetKualitas? preset;

  static final _polaNama = RegExp(
    r'^Rekaman_(\d{4})(\d{2})(\d{2})_(\d{2})(\d{2})(\d{2})',
  );

  /// Nama berkas sudah memuat waktu mulai dalam WIB. Bila tidak cocok, pakai waktu ubah berkas.
  static DateTime waktuDari(String nama, int diubahMs) {
    final m = _polaNama.firstMatch(nama);
    if (m == null) {
      final wib = DateTime.fromMillisecondsSinceEpoch(
        diubahMs,
        isUtc: true,
      ).add(const Duration(hours: 7));
      return DateTime(
        wib.year,
        wib.month,
        wib.day,
        wib.hour,
        wib.minute,
        wib.second,
      );
    }
    final n = [for (var i = 1; i <= 6; i++) int.parse(m.group(i)!)];
    return DateTime(n[0], n[1], n[2], n[3], n[4], n[5]);
  }

  factory Rekaman.dariMap(Map<Object?, Object?> data) {
    final nama = data['nama'] as String;
    final durasiMs = (data['durasiMs'] as num?)?.toInt();
    return Rekaman(
      id: data['id'] as String,
      nama: nama,
      path: data['path'] as String,
      ukuranBytes: (data['ukuranBytes'] as num).toInt(),
      waktu: waktuDari(nama, (data['diubahMs'] as num?)?.toInt() ?? 0),
      durasi: durasiMs == null ? null : Duration(milliseconds: durasiMs),
      rusak: data['rusak'] == true,
      sumber: SumberSuara.values
          .where((s) => s.name == data['sumber'])
          .firstOrNull,
      preset: PresetKualitas.values
          .where((p) => p.name == data['preset'])
          .firstOrNull,
    );
  }
}

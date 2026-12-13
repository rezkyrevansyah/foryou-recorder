import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/models/rekaman.dart';
import 'package:foryou_recorder/util/format_rekaman.dart';

void main() {
  test('tanggal-jam memakai bulan singkat Indonesia dan WIB', () {
    expect(
      FormatRekaman.tanggalJam(DateTime(2026, 12, 13, 14, 30)),
      '13 Des 2026, 14.30 WIB',
    );
    expect(
      FormatRekaman.tanggalJam(DateTime(2026, 5, 1, 9, 5)),
      '1 Mei 2026, 09.05 WIB',
    );
  });

  test('tanggal-jam dan ukuran dalam bahasa Inggris', () {
    expect(
      FormatRekaman.tanggalJam(DateTime(2026, 5, 1, 9, 5), bahasa: 'en'),
      '1 May 2026, 09:05 WIB',
    );
    expect(
      FormatRekaman.ukuran((1.5 * 1024 * 1024).round(), bahasa: 'en'),
      '1.5 MB',
    );
    expect(FormatRekaman.durasi(null, tidakDiketahui: 'Unknown'), 'Unknown');
  });

  test('durasi mm:ss, jj:mm:ss, dan tidak diketahui', () {
    expect(FormatRekaman.durasi(const Duration(seconds: 85)), '01:25');
    expect(
      FormatRekaman.durasi(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
    expect(FormatRekaman.durasi(null), 'Tidak diketahui');
  });

  test('ukuran berkas', () {
    expect(FormatRekaman.ukuran(84 * 1024 * 1024), '84 MB');
    expect(FormatRekaman.ukuran((1.5 * 1024 * 1024).round()), '1,5 MB');
    expect(FormatRekaman.ukuran(512 * 1024), '512 KB');
    expect(FormatRekaman.ukuran(3 * 1024 * 1024 * 1024), '3 GB');
  });

  test('waktu rekaman dibaca dari nama berkas, bukan dari jam perangkat', () {
    expect(
      Rekaman.waktuDari('Rekaman_20261213_143005.mp4', 0),
      DateTime(2026, 12, 13, 14, 30, 5),
    );
    // Nama tak dikenal: waktu ubah (UTC) digeser ke WIB.
    final utc = DateTime.utc(2026, 12, 13, 7, 0).millisecondsSinceEpoch;
    expect(Rekaman.waktuDari('lain.mp4', utc), DateTime(2026, 12, 13, 14, 0));
  });
}

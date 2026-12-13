import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_repository.dart';
import 'helpers.dart';

Future<AplikasiUji> _bukaHasil(WidgetTester tester, FakeRepository repo) async {
  final app = await bukaAplikasi(tester, repo: repo);
  await tester.tap(find.text('Hasil Rekaman'));
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('daftar menampilkan catatan, jumlah, item, dan penanda Rusak', (
    tester,
  ) async {
    await _bukaHasil(
      tester,
      FakeRepository([
        contohRekaman('Rekaman_20261213_143005'),
        contohRekaman(
          'Rekaman_20261213_121023',
          rusak: true,
          detik: 18,
          ukuran: 16 * 1024 * 1024,
        ),
      ]),
    );

    expect(find.text('PENYIMPANAN LOKAL'), findsOneWidget);
    expect(find.text('2 rekaman di aplikasi'), findsOneWidget);
    expect(
      find.text(
        'Rekaman di sini belum ada di galeri dan akan hilang bila aplikasi dihapus atau datanya dibersihkan.',
      ),
      findsOneWidget,
    );
    expect(find.text('Rekaman_20261213_143005.mp4'), findsOneWidget);
    expect(find.text('13 Des 2026, 14.30 WIB'), findsOneWidget);
    expect(find.text('01:25 · 84 MB'), findsOneWidget);
    // Rekaman rusak: durasi tidak terbaca dan ada penanda teks Rusak.
    expect(find.text('Tidak diketahui · 16 MB'), findsOneWidget);
    expect(find.text('Rusak'), findsOneWidget);
  });

  testWidgets('keadaan kosong punya pesan PRD dan jalan kembali ke Beranda', (
    tester,
  ) async {
    await _bukaHasil(tester, FakeRepository());

    expect(
      find.text('Belum ada rekaman. Mulai merekam dari Beranda.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Ke Beranda').first);
    await tester.pumpAndSettle();
    expect(find.text('Siap merekam'), findsOneWidget);
  });

  testWidgets('gagal memuat menampilkan pesan PRD dan Coba Lagi memuat ulang', (
    tester,
  ) async {
    final repo = FakeRepository([contohRekaman('Rekaman_20261213_143005')])
      ..gagalDaftar = true;
    await _bukaHasil(tester, repo);

    expect(
      find.text('Data rekaman belum dapat dimuat. Silakan coba lagi.'),
      findsOneWidget,
    );
    expect(find.text('Ke Beranda'), findsOneWidget);

    repo.gagalDaftar = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Rekaman_20261213_143005.mp4'), findsOneWidget);
  });

  testWidgets('mengetuk item membuka Pratinjau rekaman itu', (tester) async {
    await _bukaHasil(
      tester,
      FakeRepository([contohRekaman('Rekaman_20261213_143005')]),
    );

    await tester.tap(find.text('Rekaman_20261213_143005.mp4'));
    await tester.pumpAndSettle();

    expect(find.text('Pratinjau Rekaman'), findsOneWidget);
    expect(find.text('Belum disimpan'), findsOneWidget);
    expect(find.text('Simpan ke Galeri'), findsOneWidget);
    expect(find.byKey(const ValueKey('pemutar')), findsOneWidget);
  });
}

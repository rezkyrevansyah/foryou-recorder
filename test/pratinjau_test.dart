import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/recorder/rekaman_repository.dart';

import 'fake_repository.dart';
import 'helpers.dart';

const _id = 'Rekaman_20261213_143005';

Future<AplikasiUji> _bukaPratinjau(
  WidgetTester tester,
  FakeRepository repo,
) async {
  final app = await bukaAplikasi(tester, repo: repo);
  await tester.tap(find.text('Hasil Rekaman'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('$_id.mp4'));
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('Pratinjau menampilkan keterangan lengkap dan tiga tindakan', (
    tester,
  ) async {
    await _bukaPratinjau(tester, FakeRepository([contohRekaman(_id)]));

    expect(find.text('$_id.mp4'), findsOneWidget);
    expect(find.text('13 Des 2026, 14.30 WIB'), findsOneWidget);
    expect(find.text('01:25'), findsOneWidget);
    expect(find.text('84 MB'), findsOneWidget);
    expect(find.text('Suara internal'), findsOneWidget);
    expect(find.text('Standar · 1080p, 30 fps'), findsOneWidget);
    for (final t in ['Simpan ke Galeri', 'Bagikan', 'Hapus']) {
      expect(find.text(t), findsOneWidget);
    }
  });

  testWidgets(
    'Simpan ke Galeri: kembali ke Hasil Rekaman dengan notifikasi dan tanpa salinan',
    (tester) async {
      final repo = FakeRepository([
        contohRekaman(_id),
        contohRekaman('Rekaman_20261213_131412'),
      ]);
      await _bukaPratinjau(tester, repo);

      await tester.tap(find.text('Simpan ke Galeri'));
      await tester.pumpAndSettle();

      expect(repo.panggilan, contains('simpan:$_id'));
      expect(find.text('Rekaman disimpan ke galeri.'), findsOneWidget);
      expect(find.text('1 rekaman di aplikasi'), findsOneWidget);
      expect(
        find.text('$_id.mp4'),
        findsNothing,
      ); // tidak ada salinan ganda di aplikasi
      expect(find.text('Rekaman_20261213_131412.mp4'), findsOneWidget);
    },
  );

  testWidgets('selama menyimpan semua tombol nonaktif dan label berubah', (
    tester,
  ) async {
    final repo = FakeRepository([contohRekaman(_id)])
      ..tahanSimpan = Completer<void>();
    await _bukaPratinjau(tester, repo);

    await tester.tap(find.text('Simpan ke Galeri'));
    await tester.pump();

    expect(find.text('Menyimpan…'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Menyimpan…'))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Bagikan'),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Hapus'))
          .onPressed,
      isNull,
    );

    repo.tahanSimpan!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Rekaman disimpan ke galeri.'), findsOneWidget);
  });

  testWidgets(
    'gagal simpan: pesan PRD tampil, tetap di layar yang sama, rekaman utuh',
    (tester) async {
      final repo = FakeRepository([contohRekaman(_id)])
        ..gagalSimpan = const GalatRekaman('gagal');
      await _bukaPratinjau(tester, repo);

      await tester.tap(find.text('Simpan ke Galeri'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Rekaman belum dapat disimpan ke galeri. Rekaman tetap aman di aplikasi.',
        ),
        findsOneWidget,
      );
      expect(find.text('Pratinjau Rekaman'), findsOneWidget);
      expect(repo.items, hasLength(1));
      // Tombol aktif lagi, jadi pengguna bisa mencoba ulang.
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Simpan ke Galeri'),
            )
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('Hapus meminta konfirmasi; Batal tidak menghapus', (
    tester,
  ) async {
    final repo = FakeRepository([contohRekaman(_id)]);
    await _bukaPratinjau(tester, repo);

    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus rekaman ini?'), findsOneWidget);
    expect(
      find.text('Rekaman yang dihapus tidak dapat dikembalikan.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(repo.panggilan.where((p) => p.startsWith('hapus')), isEmpty);
    expect(find.text('Pratinjau Rekaman'), findsOneWidget);
  });

  testWidgets(
    'Hapus setelah konfirmasi: kembali ke Hasil Rekaman dengan "Rekaman dihapus."',
    (tester) async {
      final repo = FakeRepository([contohRekaman(_id)]);
      await _bukaPratinjau(tester, repo);

      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Hapus'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.panggilan, contains('hapus:$_id'));
      expect(find.text('Rekaman dihapus.'), findsOneWidget);
      expect(
        find.text('Belum ada rekaman. Mulai merekam dari Beranda.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Bagikan memanggil menu bagikan dan rekaman tetap ada', (
    tester,
  ) async {
    final repo = FakeRepository([contohRekaman(_id)]);
    await _bukaPratinjau(tester, repo);

    await tester.tap(find.text('Bagikan'));
    await tester.pumpAndSettle();

    expect(repo.panggilan, contains('bagikan:$_id'));
    expect(repo.items, hasLength(1));
    expect(find.text('Pratinjau Rekaman'), findsOneWidget);
  });

  testWidgets('rekaman Rusak: tidak diputar, hanya tombol Hapus (TB-08)', (
    tester,
  ) async {
    await _bukaPratinjau(
      tester,
      FakeRepository([contohRekaman(_id, rusak: true)]),
    );

    expect(find.text('Rekaman Rusak'), findsOneWidget);
    expect(find.text('Rekaman ini tidak dapat diputar.'), findsOneWidget);
    expect(find.byKey(const ValueKey('pemutar')), findsNothing);
    expect(find.text('Simpan ke Galeri'), findsNothing);
    expect(find.text('Bagikan'), findsNothing);
    expect(find.text('Hapus'), findsOneWidget);
  });

  testWidgets(
    'rekaman tidak ada: pesan PRD dan jalan kembali ke Hasil Rekaman',
    (tester) async {
      final repo = FakeRepository([contohRekaman(_id)]);
      await _bukaPratinjau(tester, repo);
      // Rekaman hilang saat layar terbuka, lalu pengguna menyimpan.
      repo.items.clear();
      repo.gagalSimpan = const GalatRekaman('tidak_ditemukan');

      await tester.tap(find.text('Simpan ke Galeri'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Rekaman tidak ditemukan. Mungkin sudah disimpan atau dihapus.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Kembali ke Hasil Rekaman'));
      await tester.pumpAndSettle();
      expect(
        find.text('Belum ada rekaman. Mulai merekam dari Beranda.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('rekaman selesai dari perekaman langsung membuka Pratinjau', (
    tester,
  ) async {
    final repo = FakeRepository();
    final app = await bukaAplikasi(tester, repo: repo);

    repo.items.add(contohRekaman(_id));
    app.platform.kirim({
      'tipe': 'selesai',
      'id': _id,
      'alasan': 'pengguna',
      'durasiMs': 85000,
      'ukuranBytes': 1000,
      'sumber': 'suaraInternal',
    });
    await tester.pumpAndSettle();

    expect(find.text('Pratinjau Rekaman'), findsOneWidget);
    expect(find.text('$_id.mp4'), findsOneWidget);
    expect(
      find.text('Rekaman dihentikan karena ruang penyimpanan hampir penuh.'),
      findsNothing,
    );
  });

  testWidgets(
    'berhenti otomatis karena ruang penuh: Pratinjau memberi tahu alasannya',
    (tester) async {
      final repo = FakeRepository();
      final app = await bukaAplikasi(tester, repo: repo);

      repo.items.add(contohRekaman(_id));
      app.platform.kirim({
        'tipe': 'selesai',
        'id': _id,
        'alasan': 'ruang_penuh',
        'durasiMs': 85000,
        'ukuranBytes': 1000,
        'sumber': 'suaraInternal',
      });
      await tester.pumpAndSettle();

      expect(
        find.text('Rekaman dihentikan karena ruang penyimpanan hampir penuh.'),
        findsOneWidget,
      );
      expect(find.text('Simpan ke Galeri'), findsOneWidget);
    },
  );
}

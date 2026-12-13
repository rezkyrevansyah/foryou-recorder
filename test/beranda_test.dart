import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/recorder/perekam_controller.dart';
import 'package:foryou_recorder/recorder/perekam_platform.dart';

import 'fake_platform.dart';
import 'fake_repository.dart';
import 'fake_store.dart';
import 'package:foryou_recorder/recorder/pengaturan_controller.dart';
import 'helpers.dart';
import 'package:foryou_recorder/screens/hitung_mundur_view.dart';
import 'package:foryou_recorder/widgets/tombol_rekam.dart';

const _kunciSumber = {
  'Suara internal': 'suaraInternal',
  'Mikrofon': 'mikrofon',
  'Tanpa suara': 'tanpaSuara',
};

Finder _centang(String judul) => find.descendant(
  of: find.byKey(ValueKey('pilihan-${_kunciSumber[judul]}')),
  matching: find.byKey(const ValueKey('terpilih')),
);

Future<FakePlatform> _buka(
  WidgetTester tester, {
  FakePlatform? platform,
}) async => (await bukaAplikasi(tester, platform: platform)).platform;

Future<void> _giliran(WidgetTester tester) => giliran(tester);

/// Angka hitung mundur saja, bukan lencana navigasi yang bisa bertuliskan sama.
Finder _angka(String n) =>
    find.descendant(of: find.byType(HitungMundurView), matching: find.text(n));

void main() {
  testWidgets(
    'Beranda menampilkan keadaan Siap merekam dengan Suara internal terpilih',
    (tester) async {
      await _buka(tester);

      expect(find.text('Siap merekam'), findsOneWidget);
      expect(find.text('Standar · 1080p, 30 fps'), findsOneWidget);
      expect(find.text('Rekaman tetap di perangkat ini.'), findsOneWidget);
      expect(_centang('Suara internal'), findsOneWidget);
      expect(_centang('Mikrofon'), findsNothing);
    },
  );

  testWidgets(
    'memilih sumber suara memindahkan centang dan dikirim saat Mulai Rekam',
    (tester) async {
      final p = await _buka(tester);

      await tester.tap(find.text('Mikrofon'));
      await _giliran(tester);
      expect(_centang('Mikrofon'), findsOneWidget);
      expect(_centang('Suara internal'), findsNothing);

      await tester.tap(find.text('Mulai Rekam'));
      await _giliran(tester);
      expect(p.panggilan, contains('siapkan:mikrofon'));
      await tester.pump(const Duration(seconds: 4)); // selesaikan hitung mundur
    },
  );

  testWidgets('baris kualitas membuka tab Pengaturan', (tester) async {
    await _buka(tester);

    await tester.tap(find.text('Kualitas rekaman'));
    await tester.pumpAndSettle();

    expect(find.text('PREFERENSI REKAMAN'), findsOneWidget);
    expect(find.text('Siap merekam'), findsNothing);
  });

  testWidgets(
    'Android di bawah 10: Suara internal nonaktif dan Mikrofon jadi bawaan',
    (tester) async {
      await _buka(tester, platform: FakePlatform(versi: 28));

      expect(
        find.text('Suara internal memerlukan Android 10 ke atas.'),
        findsOneWidget,
      );
      expect(_centang('Mikrofon'), findsOneWidget);
      await tester.tap(find.text('Suara internal'));
      await _giliran(tester);
      expect(_centang('Suara internal'), findsNothing);
    },
  );

  testWidgets(
    'izin layar ditolak: pesan PRD tampil dan Beranda tetap bisa dipakai',
    (tester) async {
      final p = await _buka(
        tester,
        platform: FakePlatform(
          hasilSiap: const HasilSiap(ok: false, kode: 'izin_layar_ditolak'),
        ),
      );

      await tester.tap(find.text('Mulai Rekam'));
      await _giliran(tester);

      expect(
        find.text('Izin perekaman layar diperlukan untuk mulai merekam.'),
        findsOneWidget,
      );
      expect(find.text('Mulai Rekam'), findsOneWidget);
      expect(p.panggilan, isNot(contains('mulai:standar')));
    },
  );

  testWidgets('izin mikrofon ditolak: dua tombol pengganti tampil', (
    tester,
  ) async {
    await _buka(
      tester,
      platform: FakePlatform(
        hasilSiap: const HasilSiap(ok: false, kode: 'izin_mikrofon_ditolak'),
      ),
    );
    await tester.tap(find.text('Mikrofon'));
    await _giliran(tester);
    await tester.tap(find.text('Mulai Rekam'));
    await _giliran(tester);

    expect(
      find.text('Izin mikrofon diperlukan untuk merekam suara luar.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Tanpa suara').last);
    await tester.tap(find.text('Tanpa suara').last);
    await _giliran(tester);
    expect(
      find.text('Izin mikrofon diperlukan untuk merekam suara luar.'),
      findsNothing,
    );
    expect(_centang('Tanpa suara'), findsOneWidget);
  });

  testWidgets(
    'alur lengkap: hitung mundur 3-2-1, merekam, jeda, lanjut, berhenti',
    (tester) async {
      final app = await bukaAplikasi(
        tester,
        repo: FakeRepository([contohRekaman('Rekaman_20261213_143005')]),
      );
      final p = app.platform;

      await tester.tap(find.text('Mulai Rekam'));
      await _giliran(tester);
      expect(find.text('Hitung mundur'), findsOneWidget);
      expect(_angka('3'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(_angka('2'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(_angka('1'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await _giliran(tester);
      expect(
        p.panggilan,
        containsAllInOrder([
          'siapkan:suaraInternal',
          'mulai:standar',
          'latarBelakang',
        ]),
      );

      p.kirim({'tipe': 'status', 'status': 'merekam', 'durasiMs': 0});
      await _giliran(tester);
      expect(find.text('Sedang Merekam'), findsOneWidget);
      expect(find.text('Mulai Rekam'), findsNothing);

      p.kirim({'tipe': 'tik', 'durasiMs': 85000});
      await _giliran(tester);
      expect(find.text('00:01:25'), findsOneWidget);

      await tester.tap(find.text('Jeda'));
      p.kirim({'tipe': 'status', 'status': 'dijeda', 'durasiMs': 85000});
      await _giliran(tester);
      expect(
        find.text('Durasi berhenti selama rekaman dijeda.'),
        findsOneWidget,
      );
      expect(find.text('Lanjut'), findsOneWidget);

      await tester.tap(find.text('Berhenti'));
      expect(p.panggilan, contains('berhenti'));
      p.kirim({
        'tipe': 'selesai',
        'id': 'Rekaman_20261213_143005',
        'alasan': 'pengguna',
        'durasiMs': 85000,
        'ukuranBytes': 1000,
        'sumber': 'suaraInternal',
      });
      await tester.pumpAndSettle();
      // Berhenti membuka Pratinjau rekaman itu (PRD F01).
      expect(find.text('Pratinjau Rekaman'), findsOneWidget);
      expect(find.text('Rekaman_20261213_143005.mp4'), findsOneWidget);
    },
  );

  testWidgets('rekaman kurang dari 1 detik: pesan PRD tampil di Beranda', (
    tester,
  ) async {
    final p = await _buka(tester);
    p.kirim({'tipe': 'terlalu_singkat'});
    await _giliran(tester);
    expect(
      find.text('Rekaman terlalu singkat dan tidak disimpan.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'aplikasi dibuka saat rekaman masih berjalan: langsung ke Sedang Merekam',
    (tester) async {
      final p = FakePlatform()
        ..statusAwal = {'status': 'merekam', 'durasiMs': 5000};
      await _buka(tester, platform: p);
      expect(find.text('Sedang Merekam'), findsOneWidget);
      expect(find.text('00:00:05'), findsOneWidget);
    },
  );

  group('status siap', () {
    testWidgets('ruang cukup: penanda Siap merekam dan tombol aktif', (
      tester,
    ) async {
      await _buka(tester);

      expect(find.text('Siap merekam'), findsOneWidget);
      expect(find.text('Ruang penyimpanan kurang'), findsNothing);
      expect(
        tester.widget<TombolRekam>(find.byType(TombolRekam)).onTap,
        isNotNull,
      );
    });

    testWidgets(
      'ruang di bawah 200 MB: penanda peringatan dan tombol nonaktif',
      (tester) async {
        final p = FakePlatform()..ruangBebas = 150 * 1024 * 1024;
        await _buka(tester, platform: p);

        expect(find.text('Ruang penyimpanan kurang'), findsOneWidget);
        expect(find.text('Siap merekam'), findsNothing);
        expect(
          tester.widget<TombolRekam>(find.byType(TombolRekam)).onTap,
          isNull,
        );

        await tester.tap(find.text('Mulai Rekam'));
        await giliran(tester);
        expect(p.panggilan.where((c) => c.startsWith('siapkan')), isEmpty);
      },
    );

    test(
      'segarkanRuang memakai batas 200 MB dan menganggap gagal baca cukup',
      () async {
        final p = FakePlatform();
        final c = PerekamController(p, PengaturanController(FakeStore()));
        p.ruangBebas = PerekamController.ruangMinimalBytes - 1;
        await c.segarkanRuang();
        expect(c.ruangCukup, isFalse);
        p.ruangBebas = PerekamController.ruangMinimalBytes;
        await c.segarkanRuang();
        expect(c.ruangCukup, isTrue);
        p.ruangBebas = null;
        await c.segarkanRuang();
        expect(c.ruangCukup, isTrue);
        c.dispose();
      },
    );
  });

  test('hasil yang tertunda dibaca saat aplikasi dibuka', () async {
    final p = FakePlatform()
      ..tertunda = {
        'tipe': 'selesai',
        'id': 'a',
        'alasan': 'ruang_penuh',
        'durasiMs': 4000,
        'ukuranBytes': 10,
        'sumber': 'tanpaSuara',
      };
    final c = PerekamController(p, PengaturanController(FakeStore()));
    await c.mulaiMemantau();
    expect(c.rekamanTerakhir?.otomatis, isTrue);
    c.dispose();
  });
}

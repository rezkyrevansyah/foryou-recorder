import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/models/bahasa_aplikasi.dart';
import 'package:foryou_recorder/models/pengaturan.dart';
import 'package:foryou_recorder/models/preset_kualitas.dart';
import 'package:foryou_recorder/models/sumber_suara.dart';
import 'package:foryou_recorder/recorder/pengaturan_controller.dart';
import 'package:foryou_recorder/widgets/kartu_sakelar.dart';
import 'package:foryou_recorder/widgets/nav_bawah.dart';

import 'fake_store.dart';
import 'helpers.dart';

Future<AplikasiUji> _bukaPengaturan(
  WidgetTester tester, {
  FakeStore? store,
}) async {
  final app = await bukaAplikasi(tester, store: store);
  await tester.tap(find.text('Pengaturan'));
  await tester.pumpAndSettle();
  return app;
}

void main() {
  group('layar Pengaturan', () {
    testWidgets(
      'menampilkan tiga preset dengan perkiraan ukuran, sakelar, dan tautan Tentang',
      (tester) async {
        await _bukaPengaturan(tester);

        expect(find.text('PREFERENSI REKAMAN'), findsOneWidget);
        expect(
          find.text(
            'Perubahan tersimpan otomatis dan berlaku untuk rekaman berikutnya.',
          ),
          findsOneWidget,
        );
        expect(find.text('720p, 30 fps · sekitar 30 MB/menit'), findsOneWidget);
        expect(
          find.text('1080p, 30 fps · sekitar 60 MB/menit'),
          findsOneWidget,
        );
        expect(
          find.text('1080p, 60 fps · sekitar 90 MB/menit'),
          findsOneWidget,
        );
        expect(
          find.text('Ukuran sebenarnya bergantung pada isi rekaman.'),
          findsOneWidget,
        );
        expect(find.text('Hitung mundur 3 detik'), findsOneWidget);
        expect(find.text('Tentang dan Catatan'), findsOneWidget);
        expect(
          tester.widget<Sakelar>(find.byType(Sakelar)).nilai,
          isTrue,
        ); // bawaan hidup
      },
    );

    testWidgets('memilih preset langsung tersimpan dan tampil terpilih', (
      tester,
    ) async {
      final app = await _bukaPengaturan(tester);

      await tester.tap(find.text('Tinggi'));
      await tester.pumpAndSettle();

      expect(app.store.tersimpan.preset, PresetKualitas.tinggi);
      Finder centang(String nama) => find.descendant(
        of: find.byKey(ValueKey('preset-$nama')),
        matching: find.byKey(const ValueKey('terpilih')),
      );
      expect(centang('tinggi'), findsOneWidget);
      expect(centang('standar'), findsNothing);
      // Beranda ikut menampilkan preset aktif yang baru.
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1080p, 60 fps'), findsOneWidget);
    });

    testWidgets(
      'sakelar hitung mundur tersimpan dan hitung mundur dilewati saat mati',
      (tester) async {
        final app = await _bukaPengaturan(tester);

        await tester.tap(find.text('Hitung mundur 3 detik'));
        await tester.pumpAndSettle();
        expect(app.store.tersimpan.hitungMundur, isFalse);
        expect(tester.widget<Sakelar>(find.byType(Sakelar)).nilai, isFalse);

        await tester.tap(find.text('Beranda'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mulai Rekam'));
        await giliran(tester);
        expect(find.text('Hitung mundur'), findsNothing);
        expect(app.platform.panggilan, contains('mulai:standar'));
      },
    );

    testWidgets(
      'gagal menyimpan: pesan PRD tampil dan pilihan lama tetap dipakai',
      (tester) async {
        final store = FakeStore()..gagalTulis = true;
        await _bukaPengaturan(tester, store: store);

        await tester.tap(find.text('Hemat'));
        await tester.pumpAndSettle();

        expect(
          find.text('Pengaturan belum dapat disimpan. Silakan coba lagi.'),
          findsOneWidget,
        );
        expect(store.tersimpan.preset, PresetKualitas.standar);

        // Setelah berhasil, pesan hilang.
        store.gagalTulis = false;
        await tester.tap(find.text('Hemat'));
        await tester.pumpAndSettle();
        expect(
          find.text('Pengaturan belum dapat disimpan. Silakan coba lagi.'),
          findsNothing,
        );
        expect(store.tersimpan.preset, PresetKualitas.hemat);
      },
    );

    testWidgets('pengaturan tersimpan dipulihkan saat aplikasi dibuka', (
      tester,
    ) async {
      final app = await bukaAplikasi(
        tester,
        store: FakeStore(
          const Pengaturan(
            preset: PresetKualitas.hemat,
            hitungMundur: false,
            sumber: SumberSuara.tanpaSuara,
          ),
        ),
      );
      expect(find.textContaining('720p, 30 fps'), findsOneWidget);
      expect(app.store.jumlahTulis, 0); // membaca tidak menulis ulang

      await tester.tap(find.text('Mulai Rekam'));
      await giliran(tester);
      expect(
        find.text('Hitung mundur'),
        findsNothing,
      ); // hitung mundur mati diingat
      expect(app.platform.panggilan, contains('mulai:hemat'));
    });

    testWidgets('sumber suara terakhir diingat untuk sesi berikutnya', (
      tester,
    ) async {
      final app = await bukaAplikasi(tester);

      await tester.tap(find.text('Mikrofon'));
      await tester.pumpAndSettle();
      expect(app.store.tersimpan.sumber, SumberSuara.mikrofon);
    });
  });

  group('layar Tentang dan Catatan', () {
    testWidgets('memuat versi, pernyataan privasi, dan empat catatan pemakaian', (
      tester,
    ) async {
      await _bukaPengaturan(tester);
      await tester.ensureVisible(find.text('Tentang dan Catatan'));
      await tester.pump(); // tata letak sliver bergeser pada bingkai berikutnya
      await tester.tap(find.text('Tentang dan Catatan'));
      await tester.pumpAndSettle();

      expect(find.text('ForYou Recorder'), findsOneWidget);
      expect(find.text('Versi 1.0.0'), findsOneWidget);
      expect(find.text('Privasi perangkat'), findsOneWidget);
      expect(
        find.text(
          'Aplikasi ini tidak memakai akun, tidak terhubung ke internet, dan tidak mengirim data apa pun.',
        ),
        findsOneWidget,
      );
      expect(find.text('Catatan pemakaian'), findsOneWidget);
      for (final nomor in ['01', '02', '03', '04']) {
        expect(find.text(nomor), findsOneWidget);
      }
      expect(find.textContaining('layar hitam'), findsOneWidget);
      // Layar turunan: tanpa bilah navigasi bawah, ada tombol kembali berbahasa Indonesia.
      expect(find.byType(NavBawah), findsNothing);
      expect(find.byKey(const ValueKey('kembali')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('kembali')));
      await tester.pumpAndSettle();
      expect(find.text('PREFERENSI REKAMAN'), findsOneWidget);
    });
  });

  group('PengaturanController', () {
    test('muat memakai bawaan bila penyimpanan rusak', () async {
      final c = PengaturanController(FakeStore()..gagalBaca = true);
      await c.muat();
      expect(c.nilai, const Pengaturan());
    });

    test(
      'perubahan yang tumpang tindih diantrekan dan tidak saling menimpa',
      () async {
        final store = FakeStore()..tahanTulis = Completer<void>();
        final c = PengaturanController(store);
        final a = c.ubahPreset(PresetKualitas.tinggi);
        final b = c.ingatSumber(SumberSuara.mikrofon);
        final d = c.ubahHitungMundur(false);
        store.tahanTulis!.complete();
        await Future.wait([a, b, d]);

        expect(store.tersimpan.preset, PresetKualitas.tinggi);
        expect(store.tersimpan.sumber, SumberSuara.mikrofon);
        expect(store.tersimpan.hitungMundur, isFalse);
      },
    );

    test('bahasa bawaan Indonesia dan perubahannya tersimpan', () async {
      final store = FakeStore();
      final c = PengaturanController(store);
      await c.muat();
      expect(c.bahasa, BahasaAplikasi.indonesia);

      await c.ubahBahasa(BahasaAplikasi.inggris);
      expect(c.bahasa, BahasaAplikasi.inggris);
      expect(store.tersimpan.bahasa, BahasaAplikasi.inggris);
    });

    test('nilai yang sama tidak ditulis ulang', () async {
      final store = FakeStore();
      final c = PengaturanController(store);
      await c.ubahPreset(PresetKualitas.standar);
      expect(store.jumlahTulis, 0);
    });

    test(
      'kegagalan menyimpan sumber suara tidak memunculkan pesan galat',
      () async {
        final c = PengaturanController(FakeStore()..gagalTulis = true);
        await c.ingatSumber(SumberSuara.mikrofon);
        expect(c.gagalSimpan, isFalse);
        expect(c.sumber, SumberSuara.suaraInternal);
      },
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/models/bahasa_aplikasi.dart';
import 'package:foryou_recorder/models/pengaturan.dart';

import 'fake_platform.dart';
import 'fake_repository.dart';
import 'fake_store.dart';
import 'helpers.dart';

void main() {
  testWidgets('bawaan Indonesia: pengguna lama tidak melihat perubahan', (
    tester,
  ) async {
    await bukaAplikasi(tester);

    expect(find.text('Siap merekam'), findsOneWidget);
    expect(find.text('Mulai Rekam'), findsOneWidget);
  });

  testWidgets('pilihan English tersimpan dipakai saat aplikasi dibuka', (
    tester,
  ) async {
    await bukaAplikasi(
      tester,
      store: FakeStore(const Pengaturan(bahasa: BahasaAplikasi.inggris)),
    );

    expect(find.text('Ready to record'), findsOneWidget);
    expect(find.text('Start Recording'), findsOneWidget);
    expect(find.text('Internal audio'), findsOneWidget);
    expect(find.text('Standard · 1080p, 30 fps'), findsOneWidget);
    expect(find.text('Recordings stay on this device.'), findsOneWidget);
    expect(find.text('Siap merekam'), findsNothing);
  });

  testWidgets('mengganti bahasa di Pengaturan langsung berlaku dan tersimpan', (
    tester,
  ) async {
    final app = await bukaAplikasi(tester);
    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('English'));
    await tester
        .pump(); // tata letak sliver baru bergeser pada bingkai berikutnya
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(app.store.tersimpan.bahasa, BahasaAplikasi.inggris);
    expect(find.text('RECORDING PREFERENCES'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('About and Notes'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to record'), findsOneWidget);

    // Kembali ke Indonesia lewat Pengaturan.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Bahasa Indonesia'));
    await tester
        .pump(); // tata letak sliver baru bergeser pada bingkai berikutnya
    await tester.tap(find.text('Bahasa Indonesia'));
    await tester.pumpAndSettle();
    expect(app.store.tersimpan.bahasa, BahasaAplikasi.indonesia);
    expect(find.text('PREFERENSI REKAMAN'), findsOneWidget);
  });

  testWidgets('daftar rekaman memakai teks, tanggal, dan ukuran English', (
    tester,
  ) async {
    await bukaAplikasi(
      tester,
      repo: FakeRepository([
        contohRekaman('Rekaman_20261213_143005', rusak: true),
        contohRekaman('Rekaman_20261213_120000'),
      ]),
      store: FakeStore(const Pengaturan(bahasa: BahasaAplikasi.inggris)),
    );

    await tester.tap(find.text('Recordings'));
    await tester.pumpAndSettle();

    expect(find.text('2 recordings in the app'), findsOneWidget);
    expect(find.text('13 Dec 2026, 12:00 WIB'), findsOneWidget);
    expect(find.text('Corrupted'), findsOneWidget);
    expect(find.textContaining('84 MB'), findsWidgets);
    expect(find.text('Unknown · 84 MB'), findsOneWidget);
  });

  testWidgets('notifikasi perekaman dikirim dalam bahasa yang dipilih', (
    tester,
  ) async {
    final p = FakePlatform();
    await bukaAplikasi(
      tester,
      platform: p,
      store: FakeStore(const Pengaturan(bahasa: BahasaAplikasi.inggris)),
    );

    await tester.tap(find.text('Start Recording'));
    await giliran(tester);
    await tester.pump(const Duration(seconds: 4)); // selesaikan hitung mundur
    await giliran(tester);

    final teks = p.teksNotifikasiTerakhir;
    expect(teks, isNotNull);
    expect(teks!.merekam, 'Recording');
    expect(teks.dijeda, 'Recording paused');
    expect(teks.jeda, 'Pause');
    expect(teks.berhenti, 'Stop');
  });
}

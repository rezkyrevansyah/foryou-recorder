import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/main.dart';

import 'fake_platform.dart';
import 'fake_repository.dart';
import 'fake_store.dart';

/// Ukuran layar acuan Figma (393 x 852).
void ukuranPonsel(WidgetTester tester) {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Beberapa putaran singkat supaya rantai async (platform palsu, stream) selesai.
Future<void> giliran(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

/// Menunggu transisi halaman selesai tanpa melewati umur pemberitahuan singkat (3 detik).
Future<void> selesaiTransisi(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

class AplikasiUji {
  AplikasiUji(this.platform, this.repo, this.store);
  final FakePlatform platform;
  final FakeRepository repo;
  final FakeStore store;
}

/// Membuka aplikasi dengan platform dan repository palsu. Pemutar video diganti kotak kosong.
Future<AplikasiUji> bukaAplikasi(
  WidgetTester tester, {
  FakePlatform? platform,
  FakeRepository? repo,
  FakeStore? store,
}) async {
  ukuranPonsel(tester);
  // Animasi dimatikan seperti pengaturan aksesibilitas, supaya titik berkedip tidak menahan pumpAndSettle.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final p = platform ?? FakePlatform();
  final r = repo ?? FakeRepository();
  final st = store ?? FakeStore();
  await tester.pumpWidget(
    ForYouApp(
      platform: p,
      repo: r,
      store: st,
      info: FakeInfo(),
      pemutarBuilder: (context, rekaman, onGagal) =>
          const SizedBox(key: ValueKey('pemutar'), height: 164),
    ),
  );
  await giliran(tester);
  return AplikasiUji(p, r, st);
}

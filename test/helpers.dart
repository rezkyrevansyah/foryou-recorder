import 'package:flutter/material.dart';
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

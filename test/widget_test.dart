import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/theme/app_colors.dart';
import 'package:foryou_recorder/theme/app_theme.dart';

import 'fake_repository.dart';
import 'helpers.dart';

void main() {
  testWidgets('kerangka punya tiga tab dan judul berganti', (tester) async {
    await bukaAplikasi(tester);

    // Judul AppBar Beranda dan tiga label navigasi.
    expect(find.text('ForYou Recorder'), findsOneWidget);
    for (final label in ['Beranda', 'Hasil Rekaman', 'Pengaturan']) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('Hasil Rekaman'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hasil Rekaman'),
      findsNWidgets(3),
    ); // AppBar, judul layar, label nav
    expect(find.text('ForYou Recorder'), findsNothing);
  });

  testWidgets('tanpa rekaman tidak ada lencana', (tester) async {
    await bukaAplikasi(tester);
    expect(find.byType(Badge), findsNothing);
  });

  testWidgets(
    'lencana menghitung rekaman belum disimpan dan tidak menghitung yang rusak',
    (tester) async {
      await bukaAplikasi(
        tester,
        repo: FakeRepository([
          contohRekaman('Rekaman_20261213_143005'),
          contohRekaman('Rekaman_20261213_131412'),
          contohRekaman('Rekaman_20261213_121023', rusak: true),
        ]),
      );
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('2')),
        findsOneWidget,
      );
    },
  );

  test('tema memakai token Figma', () {
    final scheme = AppTheme.light.colorScheme;
    expect(scheme.primary, AppColors.accentPrimary);
    expect(scheme.surface, AppColors.surfaceCanvas);
    expect(scheme.errorContainer, AppColors.feedbackErrorContainer);
    // Ikon tab aktif membaca peran ini; tanpa nilai eksplisit hasilnya putih.
    expect(scheme.onSecondaryContainer, AppColors.accentOnContainer);
    expect(AppTheme.light.extension<AppStatusColors>(), isNotNull);
  });
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foryou_recorder/theme/app_colors.dart';
import 'package:foryou_recorder/theme/app_theme.dart';

import 'fake_repository.dart';
import 'helpers.dart';

void main() {
  testWidgets('kerangka punya tiga tab dan judul berganti', (tester) async {
    await bukaAplikasi(tester);

    // Judul Beranda dan tiga label navigasi.
    expect(find.text('ForYou Recorder'), findsOneWidget);
    for (final label in ['Beranda', 'Hasil Rekaman', 'Pengaturan']) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('Hasil Rekaman'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hasil Rekaman'),
      findsNWidgets(2),
    ); // judul layar dan label nav
    expect(find.text('ForYou Recorder'), findsNothing);
  });

  testWidgets('tanpa rekaman tidak ada lencana', (tester) async {
    await bukaAplikasi(tester);
    expect(find.byKey(const ValueKey('lencana')), findsNothing);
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
        find.descendant(
          of: find.byKey(const ValueKey('lencana')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
    },
  );

  test('tema memakai font dan warna dasar dari token', () {
    final tema = AppTheme.light;
    expect(tema.scaffoldBackgroundColor, AppColors.kanvas);
    expect(tema.textTheme.bodyMedium?.fontFamily, 'Inter');
  });
}

import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

/// Pintasan `context.t.kunci` untuk teks sesuai bahasa yang dipilih.
extension TeksKonteks on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this);

  /// Kode bahasa yang sedang dipakai, untuk pemformat tanggal dan ukuran.
  String get kodeBahasa => Localizations.localeOf(this).languageCode;
}

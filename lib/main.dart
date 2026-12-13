import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter/widgets.dart';
import 'app/app_shell.dart';
import 'l10n/app_localizations.dart';
import 'recorder/daftar_rekaman_controller.dart';
import 'recorder/info_aplikasi.dart';
import 'recorder/pengaturan_controller.dart';
import 'recorder/pengaturan_store.dart';
import 'recorder/perekam_controller.dart';
import 'recorder/perekam_platform.dart';
import 'recorder/rekaman_repository.dart';
import 'screens/pratinjau_screen.dart';
import 'theme/app_text.dart';
import 'theme/app_theme.dart';

void main() => runApp(
  ForYouApp(
    platform: PerekamPlatformChannel(),
    repo: RekamanRepositoryChannel(),
    store: PengaturanStorePrefs(),
    info: InfoAplikasiChannel(),
  ),
);

class ForYouApp extends StatefulWidget {
  const ForYouApp({
    super.key,
    required this.platform,
    required this.repo,
    required this.store,
    required this.info,
    this.pemutarBuilder,
  });

  final PerekamPlatform platform;
  final RekamanRepository repo;
  final PengaturanStore store;
  final InfoAplikasi info;

  /// Untuk pengujian: pengganti pemutar video asli.
  final PemutarBuilder? pemutarBuilder;

  @override
  State<ForYouApp> createState() => _ForYouAppState();
}

class _ForYouAppState extends State<ForYouApp> {
  late final PengaturanController _pengaturan = PengaturanController(
    widget.store,
  );
  late final PerekamController _perekam = PerekamController(
    widget.platform,
    _pengaturan,
  )..mulaiMemantau();
  late final DaftarRekamanController _daftar = DaftarRekamanController(
    widget.repo,
  );

  @override
  void dispose() {
    _perekam.dispose();
    _pengaturan.dispose();
    _daftar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Bahasa mengikuti pilihan di Pengaturan. Teks bawaan Material (tooltip, dialog) ikut berganti.
    return ListenableBuilder(
      listenable: _pengaturan,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Gaya teks dasar untuk semua rute, supaya teks tanpa Material tidak jatuh ke gaya darurat.
        builder: (context, child) =>
            DefaultTextStyle(style: AppText.isi, child: child!),
        locale: Locale(_pengaturan.bahasa.kode),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: AppShell(
          perekam: _perekam,
          daftar: _daftar,
          repo: widget.repo,
          pengaturan: _pengaturan,
          info: widget.info,
          pemutarBuilder: widget.pemutarBuilder,
        ),
      ),
    );
  }
}

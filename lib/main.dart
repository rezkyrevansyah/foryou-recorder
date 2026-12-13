import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_shell.dart';
import 'recorder/daftar_rekaman_controller.dart';
import 'recorder/info_aplikasi.dart';
import 'recorder/pengaturan_controller.dart';
import 'recorder/pengaturan_store.dart';
import 'recorder/perekam_controller.dart';
import 'recorder/perekam_platform.dart';
import 'recorder/rekaman_repository.dart';
import 'screens/pratinjau_screen.dart';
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
    return MaterialApp(
      title: 'ForYou Recorder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Teks bawaan Material (tooltip, dialog, pembaca layar) dalam bahasa Indonesia. Bahasa tampilan V1 hanya Indonesia.
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AppShell(
        perekam: _perekam,
        daftar: _daftar,
        repo: widget.repo,
        pengaturan: _pengaturan,
        info: widget.info,
        pemutarBuilder: widget.pemutarBuilder,
      ),
    );
  }
}

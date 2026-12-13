import 'dart:async';

import 'package:flutter/material.dart' show MaterialPageRoute, Scaffold;
import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../models/rekaman.dart';
import '../recorder/daftar_rekaman_controller.dart';
import '../recorder/info_aplikasi.dart';
import '../recorder/pengaturan_controller.dart';
import '../recorder/perekam_controller.dart';
import '../recorder/rekaman_repository.dart';
import '../screens/beranda_screen.dart';
import '../screens/hasil_rekaman_screen.dart';
import '../screens/pengaturan_screen.dart';
import '../recorder/pratinjau_controller.dart';
import '../screens/pratinjau_screen.dart';
import '../screens/tentang_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../widgets/nav_bawah.dart';
import '../widgets/toast_app.dart';

/// Kerangka ruang kerja Pengguna: AppBar, isi tab, dan navigasi bawah (DESIGN.md Bagian 5).
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.perekam,
    required this.daftar,
    required this.repo,
    required this.pengaturan,
    required this.info,
    this.pemutarBuilder,
  });

  final PerekamController perekam;
  final PengaturanController pengaturan;
  final InfoAplikasi info;
  final DaftarRekamanController daftar;
  final RekamanRepository repo;

  /// Untuk pengujian: pengganti pemutar video asli.
  final PemutarBuilder? pemutarBuilder;

  @override
  State<AppShell> createState() => _AppShellState();
}

List<ItemNav> _tabs(AppLocalizations t, int belumDisimpan) => [
  ItemNav(judul: t.tabBeranda, ikon: AppIkon.rumah),
  ItemNav(
    judul: t.tabHasilRekaman,
    ikon: AppIkon.video,
    lencana: belumDisimpan,
  ),
  ItemNav(judul: t.tabPengaturan, ikon: AppIkon.pengaturan),
];

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _index = 0;
  String? _idDibuka;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.perekam.addListener(_rekamanSelesai);
    widget.daftar.muat();
    _rekamanSelesai();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Notifikasi perekaman dibuat di sisi native, jadi teksnya ikut bahasa yang dipilih.
    widget.perekam.teksNotifikasi = teksNotifikasi(context.t);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.perekam.removeListener(_rekamanSelesai);
    super.dispose();
  }

  // Ruang kosong bisa berubah saat aplikasi di latar belakang.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.perekam.segarkanRuang());
    }
  }

  /// Rekaman baru selesai (tombol Berhenti di aplikasi atau notifikasi): daftar dimuat ulang
  /// dan Pratinjau langsung terbuka (PRD F01 dan F03).
  void _rekamanSelesai() {
    final r = widget.perekam.rekamanTerakhir;
    // Dibandingkan per id: acara yang sama bisa datang dua kali (acara langsung dan hasil tertunda).
    if (r == null || r.id == _idDibuka) return;
    _idDibuka = r.id;
    widget.daftar.muat();
    _bukaPratinjau(r.id, otomatis: r.otomatis);
  }

  Future<void> _bukaPratinjau(String id, {bool otomatis = false}) async {
    final hasil = await Navigator.of(context).push<HasilPratinjau>(
      MaterialPageRoute(
        builder: (_) => PratinjauScreen(
          id: id,
          repo: widget.repo,
          otomatis: otomatis,
          pemutarBuilder:
              widget.pemutarBuilder ?? PratinjauScreen.pemutarBawaan,
        ),
      ),
    );
    if (!mounted) return;
    unawaited(widget.daftar.muat());
    final pesan = switch (hasil) {
      HasilPratinjau.disimpan => context.t.snackDisimpan,
      HasilPratinjau.dihapus => context.t.snackDihapus,
      _ => null,
    };
    // Pasca-aksi Simpan atau Hapus: kembali ke Hasil Rekaman dengan pemberitahuan singkat (PRD F05).
    if (pesan == null) return;
    setState(() => _index = 1);
    ToastApp.tampil(context, pesan);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kanvas,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            BerandaScreen(
              controller: widget.perekam,
              onBukaPengaturan: () => setState(() => _index = 2),
            ),
            HasilRekamanScreen(
              daftar: widget.daftar,
              repo: widget.repo,
              onBukaRekaman: (Rekaman r) => _bukaPratinjau(r.id),
              onKeBeranda: () => setState(() => _index = 0),
            ),
            PengaturanScreen(
              controller: widget.pengaturan,
              onBukaTentang: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TentangScreen(info: widget.info),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.daftar,
        builder: (context, _) => NavBawah(
          item: _tabs(context.t, widget.daftar.jumlahBelumDisimpan),
          terpilih: _index,
          onPilih: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

import '../l10n/konteks.dart';
import '../models/rekaman.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../util/format_rekaman.dart';
import 'bilah_posisi.dart';
import 'tekan.dart';

/// Pemutar rekaman: tombol putar/jeda, posisi, bilah posisi, dan durasi.
class PemutarVideo extends StatefulWidget {
  const PemutarVideo({super.key, required this.rekaman, this.onGagal});

  final Rekaman rekaman;

  /// Dipanggil sekali bila berkas tidak dapat dibuka, supaya layar menutup jalur simpan dan bagikan (TB-08).
  final VoidCallback? onGagal;

  @override
  State<PemutarVideo> createState() => _PemutarVideoState();
}

class _PemutarVideoState extends State<PemutarVideo>
    with WidgetsBindingObserver {
  late final VideoPlayerController _video = VideoPlayerController.file(
    File(widget.rekaman.path),
  );
  bool _siap = false;
  bool _gagal = false;
  double? _geser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _video.addListener(_perbarui);
    _video
        .initialize()
        .then((_) {
          if (mounted) setState(() => _siap = true);
        })
        .catchError((Object _) {
          if (!mounted) return;
          setState(() => _gagal = true);
          widget.onGagal?.call();
        });
  }

  void _perbarui() {
    if (mounted) setState(() {});
  }

  // Berhenti memutar saat aplikasi ke latar belakang atau menu bagikan terbuka.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _siap) _video.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _video.removeListener(_perbarui);
    _video.dispose();
    super.dispose();
  }

  void _ketukPutar() {
    if (!_siap) return;
    _video.value.isPlaying ? _video.pause() : _video.play();
  }

  @override
  Widget build(BuildContext context) {
    final warnaTeks = AppText.labelKecil.copyWith(color: AppColors.putihVideo);
    final total = _siap && _video.value.duration > Duration.zero
        ? _video.value.duration
        : widget.rekaman.durasi ?? Duration.zero;
    final posisi = _video.value.position > total
        ? total
        : _video.value.position;
    final nilai =
        _geser ??
        (total.inMilliseconds == 0
            ? 0.0
            : posisi.inMilliseconds / total.inMilliseconds);
    final memutar = _siap && _video.value.isPlaying;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.hitamVideo,
        borderRadius: AppRadius.circular(AppRadius.r20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          GestureDetector(
            onTap: _ketukPutar,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 140, maxHeight: 210),
              child: Center(
                child: _gagal
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.s20),
                        child: Text(
                          context.t.rekamanTidakDapatDiputar,
                          textAlign: TextAlign.center,
                          style: AppText.isi.copyWith(
                            color: AppColors.putihVideo,
                          ),
                        ),
                      )
                    : _siap
                    ? AspectRatio(
                        aspectRatio: _video.value.aspectRatio,
                        child: VideoPlayer(_video),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              0,
              AppSpacing.s16,
              AppSpacing.s4,
            ),
            child: Row(
              spacing: AppSpacing.s8,
              children: [
                Tekan(
                  onTap: _siap ? _ketukPutar : null,
                  semanticsLabel: memutar ? context.t.jeda : context.t.putar,
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      memutar ? AppIkon.jeda : AppIkon.putar,
                      size: 20,
                      color: AppColors.putihVideo,
                    ),
                  ),
                ),
                Text(FormatRekaman.durasi(posisi), style: warnaTeks),
                Expanded(
                  child: BilahPosisi(
                    nilai: nilai,
                    aktif: _siap,
                    label: context.t.posisiVideo,
                    teksNilai: FormatRekaman.durasi(total * nilai),
                    onUbah: (v) => setState(() => _geser = v),
                    onSelesai: (v) async {
                      await _video.seekTo(total * v);
                      if (mounted) setState(() => _geser = null);
                    },
                  ),
                ),
                Text(FormatRekaman.durasi(total), style: warnaTeks),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

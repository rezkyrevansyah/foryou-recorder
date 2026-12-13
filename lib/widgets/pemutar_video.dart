import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../l10n/konteks.dart';
import '../models/rekaman.dart';
import '../theme/app_tokens.dart';
import '../util/format_rekaman.dart';

/// Pemutar rekaman (Figma: "Pemutar video"): tombol putar/jeda, posisi, penggeser, dan durasi.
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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warnaTeks = text.bodySmall?.copyWith(color: scheme.onInverseSurface);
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
        color: scheme.inverseSurface,
        borderRadius: AppRadius.circular(AppRadius.r24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          GestureDetector(
            onTap: _ketukPutar,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 164, maxHeight: 260),
              child: Center(
                child: _gagal
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.s20),
                        child: Text(
                          context.t.rekamanTidakDapatDiputar,
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onInverseSurface,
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
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s4,
            ),
            child: Row(
              spacing: AppSpacing.s4,
              children: [
                IconButton(
                  tooltip: memutar ? context.t.jeda : context.t.putar,
                  onPressed: _siap ? _ketukPutar : null,
                  icon: Icon(memutar ? Icons.pause : Icons.play_arrow_outlined),
                  color: scheme.onInverseSurface,
                ),
                Text(FormatRekaman.durasi(posisi), style: warnaTeks),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      activeTrackColor: scheme.primaryContainer,
                      inactiveTrackColor: scheme.outline,
                      thumbColor: scheme.primaryContainer,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape: SliderComponentShape.noOverlay,
                      trackShape: const RoundedRectSliderTrackShape(),
                    ),
                    child: Semantics(
                      label: context.t.posisiVideo,
                      child: Slider(
                        semanticFormatterCallback: (v) =>
                            FormatRekaman.durasi(total * v),
                        value: nilai.clamp(0.0, 1.0),
                        onChanged: _siap
                            ? (v) => setState(() => _geser = v)
                            : null,
                        onChangeEnd: (v) async {
                          await _video.seekTo(total * v);
                          if (mounted) setState(() => _geser = null);
                        },
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s8),
                  child: Text(FormatRekaman.durasi(total), style: warnaTeks),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

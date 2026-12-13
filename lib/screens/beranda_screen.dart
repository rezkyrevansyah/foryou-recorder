import 'package:flutter/material.dart';

import '../models/sumber_suara.dart';
import '../recorder/perekam_controller.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../theme/app_tokens.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/catatan_privasi.dart';
import '../widgets/pilihan_radio.dart';
import 'hitung_mundur_view.dart';
import 'sedang_merekam_view.dart';

/// Rute `/` (F01 dan F02): Siap merekam, Hitung mundur, Sedang Merekam, dan Dijeda.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({
    super.key,
    required this.controller,
    this.onBukaPengaturan,
  });

  final PerekamController controller;

  /// Ketuk baris kualitas rekaman: pindah ke tab Pengaturan.
  final VoidCallback? onBukaPengaturan;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => switch (controller.fase) {
        FasePerekam.hitungMundur => HitungMundurView(
          angka: controller.angkaHitung,
          sumber: controller.sumber,
          preset: controller.preset,
        ),
        FasePerekam.merekam ||
        FasePerekam.dijeda => SedangMerekamView(controller: controller),
        _ => _BerandaSiap(
          controller: controller,
          onBukaPengaturan: onBukaPengaturan,
        ),
      },
    );
  }
}

class _BerandaSiap extends StatelessWidget {
  const _BerandaSiap({
    required this.controller,
    required this.onBukaPengaturan,
  });

  final PerekamController controller;
  final VoidCallback? onBukaPengaturan;

  static const _ikonSumber = {
    SumberSuara.suaraInternal: Icons.volume_up_outlined,
    SumberSuara.mikrofon: Icons.mic_none,
    SumberSuara.tanpaSuara: Icons.volume_off_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pesan = controller.pesan;
    final izinAudio =
        pesan == PesanPerekam.izinMikrofonDitolak ||
        pesan == PesanPerekam.izinAudioDitolak;
    final banner = pesan == null
        ? null
        : BannerPesan(teks: pesan.teks(context.t), galat: pesan.galat);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          const _PanelSiap(),
          if (banner != null && !izinAudio) banner,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s4,
            children: [
              Text(context.t.sumberSuaraLabel, style: text.titleMedium),
              for (final s in SumberSuara.values)
                PilihanRadio(
                  key: ValueKey('pilihan-${s.name}'),
                  judul: s.judul(context.t),
                  keterangan:
                      s == SumberSuara.suaraInternal &&
                          !controller.suaraInternalTersedia
                      ? context.t.internalButuhAndroid10
                      : s.keterangan(context.t),
                  ikon: _ikonSumber[s],
                  terpilih: s == controller.sumber,
                  onTap:
                      s == SumberSuara.suaraInternal &&
                          !controller.suaraInternalTersedia
                      ? null
                      : () => controller.pilihSumber(s),
                ),
            ],
          ),
          if (banner != null && izinAudio) banner,
          if (izinAudio)
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                if (controller.suaraInternalTersedia &&
                    pesan == PesanPerekam.izinMikrofonDitolak)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: AppSizes.tombolKecil,
                    ),
                    onPressed: () =>
                        controller.pilihSumber(SumberSuara.suaraInternal),
                    child: Text(context.t.gunakanSuaraInternal),
                  ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: AppSizes.tombolKecil,
                  ),
                  onPressed: () =>
                      controller.pilihSumber(SumberSuara.tanpaSuara),
                  child: Text(context.t.sumberTanpaSuara),
                ),
              ],
            ),
          _BarisKualitas(
            nilai: controller.preset.ringkas(context.t),
            onTap: onBukaPengaturan,
          ),
          FilledButton(
            onPressed: controller.fase == FasePerekam.siap
                ? controller.mulai
                : null,
            child: Text(context.t.mulaiRekam),
          ),
          const CatatanPrivasi(),
        ],
      ),
    );
  }
}

class _PanelSiap extends StatelessWidget {
  const _PanelSiap();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warna = scheme.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s16,
      ),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: AppRadius.circular(AppRadius.r28),
      ),
      child: Column(
        spacing: AppSpacing.s8,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.surface,
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Icon(Icons.adjust, size: 24, color: scheme.primary),
            ),
          ),
          Text(
            context.t.berandaSiap,
            textAlign: TextAlign.center,
            style: text.headlineLarge?.copyWith(color: warna),
          ),
          Text(
            context.t.berandaPetunjuk,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: warna),
          ),
        ],
      ),
    );
  }
}

class _BarisKualitas extends StatelessWidget {
  const _BarisKualitas({required this.nilai, required this.onTap});

  final String nilai;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.circular(AppRadius.r16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s8,
            ),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                ExcludeSemantics(
                  child: Icon(Icons.speed, size: 24, color: scheme.primary),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.t.kualitasRekaman,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(nilai, style: text.labelLarge),
                    ],
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../recorder/perekam_controller.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/catatan_privasi.dart';
import '../widgets/kartu_sesi.dart';
import '../widgets/pengantar_layar.dart';

/// Beranda saat Merekam atau Dijeda (Figma: Sedang Merekam dan Dijeda).
class SedangMerekamView extends StatelessWidget {
  const SedangMerekamView({super.key, required this.controller});

  final PerekamController controller;

  static String formatDurasi(Duration d) {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(d.inHours)}:${dua(d.inMinutes % 60)}:${dua(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final dijeda = controller.fase == FasePerekam.dijeda;
    final status = Theme.of(context).extension<AppStatusColors>()!;
    final latar = dijeda ? status.paused : status.recording;
    final isi = dijeda ? status.onPaused : status.onRecording;
    final text = Theme.of(context).textTheme;
    final pesan = controller.pesan;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          PengantarLayar(
            eyebrow: context.t.eyebrowPerekamanLayar,
            judul: dijeda ? context.t.dijeda : context.t.sedangMerekamJudul,
            keterangan: context.t.sumberTidakDapatDiubah,
          ),
          if (pesan != null)
            BannerPesan(teks: pesan.teks(context.t), galat: pesan.galat),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s20,
              vertical: AppSpacing.s16,
            ),
            decoration: BoxDecoration(
              color: latar,
              borderRadius: AppRadius.circular(AppRadius.r28),
            ),
            child: Column(
              spacing: AppSpacing.s8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.s8,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        dijeda ? Icons.pause : Icons.adjust,
                        size: 16,
                        color: isi,
                      ),
                    ),
                    Text(
                      dijeda ? context.t.dijeda : context.t.merekam,
                      style: text.labelLarge?.copyWith(color: isi),
                    ),
                  ],
                ),
                Semantics(
                  label: context.t.durasiRekamanLabel(
                    formatDurasi(controller.durasi),
                  ),
                  child: ExcludeSemantics(
                    // Pada teks besar sistem, angka mengecil agar tidak patah di tengah.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatDurasi(controller.durasi),
                        key: const ValueKey('pewaktu'),
                        style: AppTextStyles.timer.copyWith(color: isi),
                      ),
                    ),
                  ),
                ),
                Text(
                  dijeda ? context.t.durasiBerhenti : context.t.durasiRekaman,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: isi),
                ),
              ],
            ),
          ),
          KartuSesi(sumber: controller.sumber, preset: controller.preset),
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: controller.sedangMemproses
                      ? null
                      : (dijeda ? controller.lanjut : controller.jeda),
                  child: Text(dijeda ? context.t.lanjut : context.t.jeda),
                ),
              ),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: controller.sedangMemproses
                      ? null
                      : controller.berhenti,
                  child: Text(context.t.berhenti),
                ),
              ),
            ],
          ),
          const CatatanPrivasi(),
        ],
      ),
    );
  }
}

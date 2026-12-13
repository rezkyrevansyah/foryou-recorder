import 'package:flutter/widgets.dart';

import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../recorder/perekam_controller.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/catatan_privasi.dart';
import '../widgets/kartu_sesi.dart';
import '../widgets/kolom_layar.dart';
import '../widgets/pengantar_layar.dart';
import '../widgets/pil_status.dart';
import '../widgets/tombol.dart';

/// Beranda saat Merekam atau Dijeda.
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
    final pesan = controller.pesan;
    final proses = controller.sedangMemproses;

    return KolomLayar(
      children: [
        PengantarLayar(
          eyebrow: context.t.eyebrowPerekamanLayar,
          judul: dijeda ? context.t.dijeda : context.t.sedangMerekamJudul,
          keterangan: context.t.sumberTidakDapatDiubah,
        ),
        if (pesan != null)
          BannerPesan(teks: pesan.teks(context.t), galat: pesan.galat),
        const Spacer(),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s12,
            children: [
              PilStatus(
                nada: dijeda ? NadaStatus.dijeda : NadaStatus.merekam,
                teks: dijeda ? context.t.dijeda : context.t.merekam,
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
                      style: AppText.pewaktu,
                    ),
                  ),
                ),
              ),
              Text(
                dijeda ? context.t.durasiBerhenti : context.t.durasiRekaman,
                textAlign: TextAlign.center,
                style: AppText.isi,
              ),
            ],
          ),
        ),
        const Spacer(),
        KartuSesi(sumber: controller.sumber, preset: controller.preset),
        Row(
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: Tombol(
                label: dijeda ? context.t.lanjut : context.t.jeda,
                gaya: GayaTombol.garis,
                onPressed: proses
                    ? null
                    : (dijeda ? controller.lanjut : controller.jeda),
              ),
            ),
            Expanded(
              child: Tombol(
                label: context.t.berhenti,
                gaya: GayaTombol.bahaya,
                onPressed: proses ? null : controller.berhenti,
              ),
            ),
          ],
        ),
        const CatatanPrivasi(),
      ],
    );
  }
}

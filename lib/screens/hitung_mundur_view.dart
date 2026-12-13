import 'package:flutter/widgets.dart';

import '../l10n/konteks.dart';
import '../models/preset_kualitas.dart';
import '../models/sumber_suara.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../widgets/catatan_privasi.dart';
import '../widgets/kartu_sesi.dart';
import '../widgets/kolom_layar.dart';
import '../widgets/pengantar_layar.dart';

/// Beranda saat hitung mundur 3, 2, 1 sebelum merekam.
class HitungMundurView extends StatelessWidget {
  const HitungMundurView({
    super.key,
    required this.angka,
    required this.sumber,
    required this.preset,
  });

  final int angka;
  final SumberSuara sumber;
  final PresetKualitas preset;

  @override
  Widget build(BuildContext context) {
    return KolomLayar(
      children: [
        PengantarLayar(
          eyebrow: context.t.eyebrowPerekamanLayar,
          judul: context.t.hitungMundurJudul,
        ),
        const Spacer(),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s16,
            children: [
              Text(context.t.mulaiDalam, style: AppText.isi),
              Semantics(
                liveRegion: true,
                label: context.t.mulaiDalamAngka(angka),
                child: ExcludeSemantics(
                  child: Container(
                    width: 168,
                    height: 168,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.permukaan,
                      border: Border.all(color: AppColors.garis, width: 1.5),
                    ),
                    child: Text(
                      '$angka',
                      style: AppText.pewaktu.copyWith(fontSize: 80, height: 1),
                    ),
                  ),
                ),
              ),
              Text(
                context.t.perekamanSegeraMulai,
                textAlign: TextAlign.center,
                style: AppText.isi,
              ),
            ],
          ),
        ),
        const Spacer(),
        KartuSesi(sumber: sumber, preset: preset),
        const CatatanPrivasi(),
      ],
    );
  }
}

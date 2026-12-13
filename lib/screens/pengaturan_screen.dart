import 'package:flutter/widgets.dart';

import '../models/bahasa_aplikasi.dart';
import '../models/preset_kualitas.dart';
import '../recorder/pengaturan_controller.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/kartu_sakelar.dart';
import '../widgets/grup_baris.dart';
import '../widgets/kartu_tautan.dart';
import '../widgets/kolom_layar.dart';
import '../widgets/pengantar_layar.dart';
import '../widgets/pilihan_radio.dart';

/// Rute `/pengaturan` (F06). Perubahan tersimpan begitu dipilih.
class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({
    super.key,
    required this.controller,
    required this.onBukaTentang,
  });

  final PengaturanController controller;
  final VoidCallback onBukaTentang;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => KolomLayar(
        children: [
          PengantarLayar(
            eyebrow: context.t.eyebrowPreferensi,
            judul: context.t.pengaturanJudul,
            keterangan: context.t.pengaturanKeterangan,
          ),
          if (controller.gagalSimpan)
            BannerPesan(
              teks: context.t.pesanPengaturanGagalSimpan,
              galat: true,
            ),
          const SizedBox(height: AppSpacing.s4),
          _Bagian(judul: context.t.kualitasRekaman),
          GrupBaris(
            children: [
              for (final preset in PresetKualitas.values)
                PilihanRadio(
                  key: ValueKey('preset-${preset.name}'),
                  judul: preset.judul(context.t),
                  keterangan:
                      '${preset.rincian} · ${preset.perkiraanUkuran(context.t)}',
                  ikon: AppIkon.kualitas,
                  terpilih: controller.preset == preset,
                  onTap: () => controller.ubahPreset(preset),
                ),
            ],
          ),
          Text(context.t.ukuranBergantung, style: AppText.kecil),
          const SizedBox(height: AppSpacing.s4),
          GrupBaris(
            children: [
              KartuSakelar(
                judul: context.t.hitungMundurKartuJudul,
                keterangan: context.t.hitungMundurKartuKet,
                nilai: controller.hitungMundur,
                onUbah: controller.ubahHitungMundur,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          _Bagian(judul: context.t.bahasaJudul),
          GrupBaris(
            children: [
              for (final bahasa in BahasaAplikasi.values)
                PilihanRadio(
                  key: ValueKey('bahasa-${bahasa.name}'),
                  judul: bahasa.nama(context.t),
                  keterangan: bahasa.keterangan(context.t),
                  ikon: AppIkon.bahasa,
                  terpilih: controller.bahasa == bahasa,
                  onTap: () => controller.ubahBahasa(bahasa),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          GrupBaris(
            children: [
              KartuTautan(
                ikon: AppIkon.info,
                judul: context.t.tentangTautanJudul,
                keterangan: context.t.tentangTautanKet,
                onTap: onBukaTentang,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bagian extends StatelessWidget {
  const _Bagian({required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(judul, style: AppText.sub));
}

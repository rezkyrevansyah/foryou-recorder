import 'package:flutter/widgets.dart';

import '../models/sumber_suara.dart';
import '../recorder/perekam_controller.dart';
import '../l10n/konteks.dart';
import '../l10n/teks_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../widgets/banner_pesan.dart';
import '../widgets/catatan_privasi.dart';
import '../widgets/grup_baris.dart';
import '../widgets/kolom_layar.dart';
import '../widgets/pil_status.dart';
import '../widgets/pilihan_radio.dart';
import '../widgets/tekan.dart';
import '../widgets/tombol.dart';
import '../widgets/tombol_rekam.dart';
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
    SumberSuara.suaraInternal: AppIkon.suara,
    SumberSuara.mikrofon: AppIkon.mikrofon,
    SumberSuara.tanpaSuara: AppIkon.senyap,
  };

  @override
  Widget build(BuildContext context) {
    final pesan = controller.pesan;
    final izinAudio =
        pesan == PesanPerekam.izinMikrofonDitolak ||
        pesan == PesanPerekam.izinAudioDitolak;
    final banner = pesan == null
        ? null
        : BannerPesan(teks: pesan.teks(context.t), galat: pesan.galat);
    final bisaMulai =
        controller.fase == FasePerekam.siap && controller.ruangCukup;
    return KolomLayar(
      children: [
        _Kepala(ruangCukup: controller.ruangCukup),
        if (banner != null && !izinAudio) banner,
        const SizedBox(height: AppSpacing.s4),
        Semantics(
          header: true,
          child: Text(context.t.sumberSuaraLabel, style: AppText.sub),
        ),
        GrupBaris(
          children: [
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
                Tombol(
                  label: context.t.gunakanSuaraInternal,
                  gaya: GayaTombol.garis,
                  tinggi: 40,
                  onPressed: () =>
                      controller.pilihSumber(SumberSuara.suaraInternal),
                ),
              Tombol(
                label: context.t.sumberTanpaSuara,
                gaya: GayaTombol.garis,
                tinggi: 40,
                onPressed: () => controller.pilihSumber(SumberSuara.tanpaSuara),
              ),
            ],
          ),
        const Spacer(),
        _BarisKualitas(
          nilai: controller.preset.ringkas(context.t),
          onTap: onBukaPengaturan,
        ),
        const SizedBox(height: AppSpacing.s8),
        Center(
          child: TombolRekam(
            label: context.t.mulaiRekam,
            onTap: bisaMulai ? controller.mulai : null,
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        const CatatanPrivasi(),
      ],
    );
  }
}

/// Judul aplikasi dan penanda status satu baris: hijau berkedip saat siap, kuning bila ruang kurang.
class _Kepala extends StatelessWidget {
  const _Kepala({required this.ruangCukup});

  final bool ruangCukup;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.s12,
      runSpacing: AppSpacing.s12,
      children: [
        Semantics(
          header: true,
          child: Text(context.t.appTitle, style: AppText.judulHalaman),
        ),
        PilStatus(
          nada: ruangCukup ? NadaStatus.siap : NadaStatus.peringatan,
          teks: ruangCukup
              ? context.t.berandaSiap
              : context.t.statusRuangKurang,
        ),
      ],
    );
  }
}

class _BarisKualitas extends StatelessWidget {
  const _BarisKualitas({required this.nilai, required this.onTap});

  final String nilai;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tekan(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: AppColors.permukaan,
          borderRadius: AppRadius.circular(AppRadius.r16),
          border: Border.all(color: AppColors.garis),
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            const ExcludeSemantics(
              child: Icon(
                AppIkon.kualitas,
                size: 20,
                color: AppColors.teksKedua,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t.kualitasRekaman, style: AppText.kecil),
                  Text(nilai, style: AppText.label),
                ],
              ),
            ),
            const ExcludeSemantics(
              child: Icon(
                AppIkon.panahKanan,
                size: 18,
                color: AppColors.teksRedup,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

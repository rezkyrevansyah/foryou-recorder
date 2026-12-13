import 'package:flutter/widgets.dart';

import '../l10n/konteks.dart';
import '../recorder/info_aplikasi.dart';
import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../widgets/header_layar.dart';
import '../widgets/kolom_layar.dart';

/// Rute `/pengaturan/tentang` (F07): versi, pernyataan privasi, dan catatan pemakaian.
class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key, required this.info});

  final InfoAplikasi info;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final catatan = [
      t.tentangCatatan1,
      t.tentangCatatan2,
      t.tentangCatatan3,
      t.tentangCatatan4,
    ];
    return ColoredBox(
      color: AppColors.kanvas,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeaderLayar(
              judul: t.tentangTautanJudul,
              onKembali: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: KolomLayar.padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s16,
                  children: [
                    _Identitas(info: info),
                    _Kotak(
                      children: [
                        Row(
                          spacing: AppSpacing.s8,
                          children: [
                            const ExcludeSemantics(
                              child: Icon(
                                AppIkon.perisai,
                                size: 18,
                                color: AppColors.hijauTeks,
                              ),
                            ),
                            Text(t.tentangPrivasiJudul, style: AppText.sub),
                          ],
                        ),
                        Text(t.tentangPrivasiIsi, style: AppText.isi),
                      ],
                    ),
                    Semantics(
                      header: true,
                      child: Text(t.tentangCatatanJudul, style: AppText.sub),
                    ),
                    _Kotak(
                      jarak: AppSpacing.s12,
                      children: [
                        for (var i = 0; i < catatan.length; i++)
                          _Catatan(nomor: i + 1, teks: catatan[i]),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Kotak extends StatelessWidget {
  const _Kotak({required this.children, this.jarak = AppSpacing.s8});

  final List<Widget> children;
  final double jarak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.permukaan,
        borderRadius: AppRadius.circular(AppRadius.r16),
        border: Border.all(color: AppColors.garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: jarak,
        children: children,
      ),
    );
  }
}

class _Identitas extends StatelessWidget {
  const _Identitas({required this.info});

  final InfoAplikasi info;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s16,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.tinta,
            borderRadius: AppRadius.circular(AppRadius.r16),
          ),
          child: Center(
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: AppColors.merah,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t.appTitle, style: AppText.judul),
              FutureBuilder<String?>(
                future: info.versi(),
                builder: (context, snapshot) {
                  final versi = snapshot.data;
                  // Tinggi baris dijaga agar tata letak tidak melonjak saat versi selesai dibaca.
                  return ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 20),
                    child: versi == null
                        ? null
                        : Text(
                            context.t.versiAplikasi(versi),
                            style: AppText.isi,
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Catatan extends StatelessWidget {
  const _Catatan({required this.nomor, required this.teks});

  final int nomor;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: [
        // Nomor hanya hiasan visual, jadi tidak dibacakan.
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              nomor.toString().padLeft(2, '0'),
              style: AppText.labelKecil.copyWith(color: AppColors.hijauTeks),
            ),
          ),
        ),
        Expanded(child: Text(teks, style: AppText.isi)),
      ],
    );
  }
}

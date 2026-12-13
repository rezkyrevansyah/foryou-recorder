import 'package:flutter/material.dart';

import '../recorder/info_aplikasi.dart';
import '../theme/app_tokens.dart';

/// Rute `/pengaturan/tentang` (F07): versi, pernyataan privasi, dan catatan pemakaian.
class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key, required this.info});

  final InfoAplikasi info;

  static const pernyataanPrivasi =
      'Aplikasi ini tidak memakai akun, tidak terhubung ke internet, dan tidak mengirim data apa pun.';

  static const catatan = [
    'Suara internal hanya dapat direkam di Android 10 ke atas dan dapat diblokir oleh sebagian aplikasi.',
    'Suara internal dapat tidak terekam bila memakai headset Bluetooth tertentu.',
    'Konten yang dilindungi aplikasi lain (misalnya layar perbankan atau layanan tontonan berbayar) dapat terekam sebagai layar hitam.',
    'Rekaman yang belum disimpan ke galeri ikut hilang bila aplikasi dihapus.',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang dan Catatan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: [
              _Identitas(info: info),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: AppRadius.circular(AppRadius.r20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s8,
                  children: [
                    Row(
                      spacing: AppSpacing.s8,
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.verified_user_outlined,
                            size: 20,
                            color: scheme.primary,
                          ),
                        ),
                        Text('Privasi perangkat', style: text.titleMedium),
                      ],
                    ),
                    Text(
                      pernyataanPrivasi,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                header: true,
                child: Text('Catatan pemakaian', style: text.titleMedium),
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: AppRadius.circular(AppRadius.r20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s12,
                  children: [
                    for (var i = 0; i < catatan.length; i++)
                      _Catatan(nomor: i + 1, teks: catatan[i]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Identitas extends StatelessWidget {
  const _Identitas({required this.info});

  final InfoAplikasi info;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: scheme.surface,
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Icon(Icons.adjust, size: 24, color: scheme.primary),
            ),
          ),
          Text(
            'ForYou Recorder',
            style: text.headlineLarge?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          FutureBuilder<String?>(
            future: info.versi(),
            builder: (context, snapshot) {
              final versi = snapshot.data;
              // Tinggi baris dijaga agar kartu tidak melonjak saat versi selesai dibaca.
              return ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 20),
                child: versi == null
                    ? null
                    : Text(
                        'Versi $versi',
                        style: text.labelLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Catatan extends StatelessWidget {
  const _Catatan({required this.nomor, required this.teks});

  final int nomor;
  final String teks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        // Nomor hanya hiasan visual, jadi tidak dibacakan.
        ExcludeSemantics(
          child: Text(
            nomor.toString().padLeft(2, '0'),
            style: text.labelSmall?.copyWith(color: scheme.primary),
          ),
        ),
        Expanded(
          child: Text(
            teks,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

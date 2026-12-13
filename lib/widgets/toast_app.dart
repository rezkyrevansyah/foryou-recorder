import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_ikon.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// Pemberitahuan singkat di bawah layar. Muncul, bertahan sebentar, lalu hilang sendiri.
abstract final class ToastApp {
  static OverlayEntry? _aktif;

  static void tampil(BuildContext context, String pesan) {
    _aktif?.remove();
    late final OverlayEntry entri;
    entri = OverlayEntry(
      builder: (_) => _IsiToast(
        pesan: pesan,
        onSelesai: () {
          if (_aktif == entri) _aktif = null;
          entri.remove();
        },
      ),
    );
    _aktif = entri;
    Overlay.of(context).insert(entri);
  }
}

class _IsiToast extends StatefulWidget {
  const _IsiToast({required this.pesan, required this.onSelesai});

  final String pesan;
  final VoidCallback onSelesai;

  @override
  State<_IsiToast> createState() => _IsiToastState();
}

class _IsiToastState extends State<_IsiToast>
    with SingleTickerProviderStateMixin {
  // Satu pengendali untuk seluruh umur: masuk 0 sampai 0,08, bertahan, keluar 0,92 sampai 1.
  // preserve: umur pemberitahuan tidak dipersingkat saat pengguna mematikan animasi di sistem.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
    animationBehavior: AnimationBehavior.preserve,
  )..forward().whenComplete(widget.onSelesai);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.paddingOf(context).bottom + 80;
    return Positioned(
      left: AppSpacing.s20,
      right: AppSpacing.s20,
      bottom: bawah,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final t = _c.value;
            final alpha = t < 0.08
                ? t / 0.08
                : (t > 0.92 ? (1 - t) / 0.08 : 1.0);
            return Opacity(
              opacity: alpha.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, 8 * (1 - alpha.clamp(0.0, 1.0))),
                child: child,
              ),
            );
          },
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              decoration: BoxDecoration(
                color: AppColors.tinta,
                borderRadius: AppRadius.circular(AppRadius.r16),
              ),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  const ExcludeSemantics(
                    child: Icon(
                      AppIkon.centang,
                      size: 18,
                      color: AppColors.hijau,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.pesan,
                      style: AppText.label.copyWith(
                        color: AppColors.permukaan,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

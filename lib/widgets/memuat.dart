import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// Penanda memuat berupa busur tipis berputar. Diam bila animasi dimatikan di sistem.
class Memuat extends StatefulWidget {
  const Memuat({super.key, this.ukuran = 24});

  final double ukuran;

  @override
  State<Memuat> createState() => _MemuatState();
}

class _MemuatState extends State<Memuat> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RotationTransition(
        turns: _c,
        child: CustomPaint(
          size: Size.square(widget.ukuran),
          painter: _BusurPainter(),
        ),
      ),
    );
  }
}

class _BusurPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final area = Offset.zero & size;
    canvas.drawArc(
      area.deflate(2),
      0,
      2 * math.pi,
      false,
      kuas..color = AppColors.garis,
    );
    canvas.drawArc(
      area.deflate(2),
      -math.pi / 2,
      math.pi * 0.6,
      false,
      kuas..color = AppColors.tinta,
    );
  }

  @override
  bool shouldRepaint(_BusurPainter lama) => false;
}

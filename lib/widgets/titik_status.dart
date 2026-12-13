import 'package:flutter/widgets.dart';

/// Titik status. Berkedip pelan bila [berkedip], kecuali pengguna mematikan animasi di sistem.
class TitikStatus extends StatefulWidget {
  const TitikStatus({
    super.key,
    required this.warna,
    this.berkedip = false,
    this.ukuran = 8,
  });

  final Color warna;
  final bool berkedip;
  final double ukuran;

  @override
  State<TitikStatus> createState() => _TitikStatusState();
}

class _TitikStatusState extends State<TitikStatus>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selaraskan();
  }

  @override
  void didUpdateWidget(TitikStatus lama) {
    super.didUpdateWidget(lama);
    _selaraskan();
  }

  void _selaraskan() {
    final boleh =
        widget.berkedip && !MediaQuery.of(context).disableAnimations;
    if (boleh && !_c.isAnimating) {
      _c.repeat();
    } else if (!boleh && _c.isAnimating) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.ukuran;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: u * 2.5,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            // Cincin melebar lalu memudar, titik di tengah tetap.
            final t = Curves.easeOut.transform(_c.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                if (_c.isAnimating)
                  Container(
                    width: u + u * 1.5 * t,
                    height: u + u * 1.5 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.warna.withValues(alpha: 0.35 * (1 - t)),
                    ),
                  ),
                Container(
                  width: u,
                  height: u,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.warna,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

/// Area yang bisa diketuk tanpa riak Material: isinya meredup sebentar saat ditekan.
class Tekan extends StatefulWidget {
  const Tekan({
    super.key,
    required this.child,
    required this.onTap,
    this.semanticsLabel,
    this.semanticsAktif = true,
  });

  final Widget child;

  /// Null membuat area nonaktif.
  final VoidCallback? onTap;

  /// Bila diisi, menggantikan teks anak sebagai label pembaca layar.
  final String? semanticsLabel;

  /// False membuat anak tidak diumumkan sebagai tombol (dipakai bila pembungkus punya semantik sendiri).
  final bool semanticsAktif;

  @override
  State<Tekan> createState() => _TekanState();
}

class _TekanState extends State<Tekan> {
  bool _ditekan = false;

  void _atur(bool nilai) {
    if (_ditekan != nilai && mounted) setState(() => _ditekan = nilai);
  }

  @override
  Widget build(BuildContext context) {
    final aktif = widget.onTap != null;
    final isi = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: aktif ? (_) => _atur(true) : null,
      onTapUp: aktif ? (_) => _atur(false) : null,
      onTapCancel: aktif ? () => _atur(false) : null,
      onTap: widget.onTap,
      child: AnimatedOpacity(
        opacity: _ditekan ? 0.55 : 1,
        duration: const Duration(milliseconds: 90),
        child: widget.child,
      ),
    );
    if (!widget.semanticsAktif) return isi;
    return Semantics(
      button: true,
      enabled: aktif,
      label: widget.semanticsLabel,
      onTap: widget.onTap,
      child: isi,
    );
  }
}

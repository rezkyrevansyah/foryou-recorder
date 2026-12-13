import 'package:flutter/widgets.dart';

import '../theme/app_tokens.dart';

/// Isi layar yang bisa digulir. Bila isi lebih pendek dari layar, `Spacer` di dalamnya mengisi sisa ruang.
class KolomLayar extends StatelessWidget {
  const KolomLayar({
    super.key,
    required this.children,
    this.jarak = AppSpacing.s16,
    this.physics,
  });

  final List<Widget> children;
  final double jarak;
  final ScrollPhysics? physics;

  static const padding = EdgeInsets.fromLTRB(
    AppSpacing.s20,
    AppSpacing.s16,
    AppSpacing.s20,
    AppSpacing.s16,
  );

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: physics,
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: jarak,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../l10n/konteks.dart';
import '../theme/app_tokens.dart';

/// Baris "Rekaman tetap di perangkat ini." di bawah layar perekaman.
class CatatanPrivasi extends StatelessWidget {
  const CatatanPrivasi({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.s8,
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.verified_user_outlined,
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
        ),
        Flexible(
          child: Text(
            context.t.catatanPrivasi,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// Filled button that shows a spinner and ignores taps while [loading].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? SizedBox(
              height: Spacing.xl - Spacing.xs,
              width: Spacing.xl - Spacing.xs,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: scheme.onPrimary,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: Spacing.xl - Spacing.xs),
                  const SizedBox(width: Spacing.sm),
                ],
                Text(label),
              ],
            ),
    );
  }
}

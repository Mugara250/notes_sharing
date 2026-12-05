import 'package:material_ui/material_ui.dart';

import '../theme/app_brand.dart';
import '../theme/spacing.dart';

/// Logo, app name (headline font) and tagline, for the login/sign-up screens.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: Spacing.xxl * 3,
          height: Spacing.xxl * 3,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(Spacing.xl),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.sticky_note_2_rounded,
                size: Spacing.xxl * 2,
                color: scheme.onPrimaryContainer,
              ),
              Positioned(
                top: Spacing.md,
                right: Spacing.md,
                child: Icon(
                  Icons.star_rounded,
                  size: Spacing.xl,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        Text(
          AppBrand.name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          AppBrand.tagline,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

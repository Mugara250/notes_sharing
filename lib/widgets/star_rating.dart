import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Amber 1-5 stars. Read-only when [onChanged] is null, tappable otherwise.
/// [value] may be fractional in read-only mode (e.g. an average).
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 20,
  });

  final double value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final n = i + 1;
        final IconData icon;
        if (value >= n - 0.25) {
          icon = Icons.star_rounded;
        } else if (value >= n - 0.75) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        final star = Icon(icon, size: size, color: AppTheme.starAmber);
        if (onChanged == null) return star;
        return InkResponse(
          onTap: () => onChanged!(n),
          radius: size,
          child: star,
        );
      }),
    );
  }
}

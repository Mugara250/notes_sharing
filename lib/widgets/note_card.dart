import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';
import 'star_rating.dart';

/// Summary card for a note. Takes plain values so it stays model-agnostic.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.title,
    required this.course,
    required this.week,
    required this.author,
    required this.average,
    required this.ratingCount,
    this.thumbnailUrl,
    this.onTap,
  });

  final String title;
  final String course;
  final int week;
  final String author;
  final double average;
  final int ratingCount;
  final String? thumbnailUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final scheme = theme.colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      '$course · Week $week',
                      style: text.bodyMedium?.copyWith(color: scheme.primary),
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      'by $author',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Spacing.sm),
                    Row(
                      children: [
                        StarRating(value: average, size: 18),
                        const SizedBox(width: Spacing.sm),
                        Text(
                          ratingCount == 0
                              ? 'No ratings yet'
                              : '${average.toStringAsFixed(1)} ($ratingCount)',
                          style: text.labelMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (thumbnailUrl != null) ...[
                const SizedBox(width: Spacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(Spacing.md),
                  child: CachedNetworkImage(
                    imageUrl: thumbnailUrl!,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        ColoredBox(color: scheme.surfaceContainerHighest),
                    errorWidget: (_, _, _) => ColoredBox(
                      color: scheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.broken_image_rounded,
                        color: scheme.outline,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

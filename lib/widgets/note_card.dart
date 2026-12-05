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
    this.rank,
    this.hiddenForReview = false,
  });

  final String title;
  final String course;
  final int week;
  final String author;
  final double average;
  final int ratingCount;
  final String? thumbnailUrl;
  final VoidCallback? onTap;

  /// Optional 1-based rank shown as a badge (Top Notes).
  final int? rank;

  /// Shows a "Hidden for review" badge (author's own hidden notes).
  final bool hiddenForReview;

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
              if (rank != null) ...[
                CircleAvatar(
                  radius: Spacing.lg,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    '$rank',
                    style: text.labelLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.md),
              ],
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
                    if (hiddenForReview) ...[
                      const SizedBox(height: Spacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.sm,
                          vertical: Spacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.errorContainer,
                          borderRadius: BorderRadius.circular(Spacing.sm),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_off_rounded,
                              size: Spacing.lg,
                              color: scheme.onErrorContainer,
                            ),
                            const SizedBox(width: Spacing.xs),
                            Text(
                              'Hidden for review',
                              style: text.labelSmall?.copyWith(
                                color: scheme.onErrorContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Spacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(Spacing.md),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: thumbnailUrl == null
                      ? _placeholder(scheme, Icons.image_rounded)
                      : CachedNetworkImage(
                          imageUrl: thumbnailUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => _placeholder(scheme, null),
                          errorWidget: (_, _, _) =>
                              _placeholder(scheme, Icons.broken_image_rounded),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(ColorScheme scheme, IconData? icon) => ColoredBox(
    color: scheme.surfaceContainerHighest,
    child: icon == null ? null : Icon(icon, color: scheme.outline),
  );
}

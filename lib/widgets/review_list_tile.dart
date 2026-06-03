import 'package:flutter/material.dart';

import '../models/review.dart';
import 'review_badge_chip.dart';

class ReviewListTile extends StatelessWidget {
  const ReviewListTile({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = review.effectiveBadge;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  review.id,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (badge != null)
                  ReviewBadgeLabel(badge: badge, compact: true)
                else
                  _UncategorizedLabel(),
              ],
            ),
            if (review.rating != null) ...[
              const SizedBox(height: 8),
              _StarRating(rating: review.rating!),
            ],
            const SizedBox(height: 10),
            Text(review.text, style: theme.textTheme.bodyMedium),
            if (review.rationale != null) ...[
              const SizedBox(height: 8),
              Text(
                review.rationale!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (review.author != null || review.date != null) ...[
              const SizedBox(height: 8),
              Text(
                [
                  if (review.author != null) review.author,
                  if (review.date != null) review.date,
                ].join(' · '),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UncategorizedLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_empty, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            'Pending',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  const _StarRating({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < rating ? Icons.star : Icons.star_border,
          size: 18,
          color: Colors.amber.shade700,
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/review.dart';

class ReviewBadgeChip extends StatelessWidget {
  const ReviewBadgeChip({
    super.key,
    required this.badge,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final ReviewBadge badge;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = badge.color(scheme);

    return FilterChip(
      selected: selected,
      showCheckmark: false,
      avatar: Icon(badge.icon, size: 18, color: selected ? color : null),
      label: Text('${badge.shortLabel} ($count)'),
      selectedColor: color.withValues(alpha: 0.15),
      side: BorderSide(color: selected ? color : scheme.outlineVariant),
      onSelected: (_) => onTap(),
    );
  }
}

class ReviewBadgeLabel extends StatelessWidget {
  const ReviewBadgeLabel({super.key, required this.badge, this.compact = false});

  final ReviewBadge badge;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = badge.color(scheme);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(badge.icon, size: compact ? 14 : 16, color: color),
          const SizedBox(width: 4),
          Text(
            compact ? badge.shortLabel : badge.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

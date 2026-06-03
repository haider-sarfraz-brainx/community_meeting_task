import 'package:flutter/material.dart';

enum ReviewBadge {
  highPriorityIssue,
  regularIssue,
  featureRequest,
  positive;

  static ReviewBadge? fromJson(String? value) {
    if (value == null) return null;
    for (final b in ReviewBadge.values) {
      if (b.name == value) return b;
    }
    return null;
  }

  String get label {
    switch (this) {
      case ReviewBadge.highPriorityIssue:
        return 'High-priority';
      case ReviewBadge.regularIssue:
        return 'Regular issue';
      case ReviewBadge.featureRequest:
        return 'Feature request';
      case ReviewBadge.positive:
        return 'Appreciated';
    }
  }

  String get shortLabel {
    switch (this) {
      case ReviewBadge.highPriorityIssue:
        return 'High';
      case ReviewBadge.regularIssue:
        return 'Regular';
      case ReviewBadge.featureRequest:
        return 'Features';
      case ReviewBadge.positive:
        return 'Positive';
    }
  }

  IconData get icon {
    switch (this) {
      case ReviewBadge.highPriorityIssue:
        return Icons.priority_high;
      case ReviewBadge.regularIssue:
        return Icons.report_problem_outlined;
      case ReviewBadge.featureRequest:
        return Icons.lightbulb_outline;
      case ReviewBadge.positive:
        return Icons.favorite_outline;
    }
  }

  Color color(ColorScheme scheme) {
    switch (this) {
      case ReviewBadge.highPriorityIssue:
        return scheme.error;
      case ReviewBadge.regularIssue:
        return const Color(0xFFE65100);
      case ReviewBadge.featureRequest:
        return scheme.primary;
      case ReviewBadge.positive:
        return const Color(0xFF2E7D32);
    }
  }
}

class ReviewScores {
  const ReviewScores({
    required this.issueSeverity,
    required this.issueBreadth,
    required this.featureIntent,
    required this.positiveSentiment,
  });

  final int issueSeverity;
  final int issueBreadth;
  final int featureIntent;
  final int positiveSentiment;

  factory ReviewScores.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ReviewScores(
        issueSeverity: 0,
        issueBreadth: 0,
        featureIntent: 0,
        positiveSentiment: 0,
      );
    }
    return ReviewScores(
      issueSeverity: json['issueSeverity'] as int? ?? 0,
      issueBreadth: json['issueBreadth'] as int? ?? 0,
      featureIntent: json['featureIntent'] as int? ?? 0,
      positiveSentiment: json['positiveSentiment'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'issueSeverity': issueSeverity,
        'issueBreadth': issueBreadth,
        'featureIntent': featureIntent,
        'positiveSentiment': positiveSentiment,
      };
}

class Review {
  const Review({
    required this.id,
    required this.text,
    this.rating,
    this.scores,
    this.badge,
    this.author,
    this.date,
    this.badgeOverride,
    this.rationale,
    this.categorized = false,
  });

  final String id;
  final String text;
  final int? rating;
  final String? author;
  final String? date;
  final ReviewScores? scores;
  final ReviewBadge? badge;
  final ReviewBadge? badgeOverride;
  final String? rationale;
  final bool categorized;

  bool get isCategorized =>
      categorized || effectiveBadge != null;

  ReviewBadge? get effectiveBadge => badgeOverride ?? badge;

  factory Review.fromJson(Map<String, dynamic> json) {
    final scoresJson = json['scores'];
    return Review(
      id: json['id'] as String,
      text: json['text'] as String,
      rating: json['rating'] as int?,
      author: json['author'] as String?,
      date: json['date'] as String?,
      scores: scoresJson == null
          ? null
          : ReviewScores.fromJson(scoresJson as Map<String, dynamic>),
      badge: ReviewBadge.fromJson(json['badge'] as String?),
      badgeOverride: ReviewBadge.fromJson(json['badgeOverride'] as String?),
      rationale: json['rationale'] as String?,
      categorized: json['categorized'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'rating': rating,
        'scores': scores?.toJson(),
        'badge': effectiveBadge?.name,
        'badgeOverride': badgeOverride?.name,
        'rationale': rationale,
        'categorized': isCategorized,
      };

  Review copyWithCategorization({
    required ReviewBadge badge,
    required ReviewScores scores,
    String? rationale,
    ReviewBadge? badgeOverride,
    int? rating,
  }) {
    return Review(
      id: id,
      text: text,
      rating: rating ?? this.rating,
      author: author,
      date: date,
      scores: scores,
      badge: badge,
      badgeOverride: badgeOverride,
      rationale: rationale,
      categorized: true,
    );
  }
}

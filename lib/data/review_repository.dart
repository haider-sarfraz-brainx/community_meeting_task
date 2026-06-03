import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/review.dart';

class ReviewRepository {
  static const _assetPath = 'assets/reviews.json';

  Future<List<Review>> loadReviews() async {
    final jsonString = await rootBundle.loadString(_assetPath);
    final decoded = json.decode(jsonString) as Map<String, dynamic>;
    final list = decoded['reviews'] as List<dynamic>;
    return list
        .map((e) => Review.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  List<Review> uncategorized(List<Review> reviews) =>
      reviews.where((r) => !r.isCategorized).toList();

  List<Review> categorized(List<Review> reviews) =>
      reviews.where((r) => r.isCategorized).toList();

  Map<ReviewBadge, List<Review>> groupByBadge(List<Review> reviews) {
    final map = <ReviewBadge, List<Review>>{
      for (final b in ReviewBadge.values) b: [],
    };
    for (final review in reviews) {
      final badge = review.effectiveBadge;
      if (badge != null) {
        map[badge]!.add(review);
      }
    }
    return map;
  }

  Map<ReviewBadge, int> countByBadge(List<Review> reviews) {
    final counts = <ReviewBadge, int>{
      for (final b in ReviewBadge.values) b: 0,
    };
    for (final review in reviews) {
      final badge = review.effectiveBadge;
      if (badge != null) {
        counts[badge] = counts[badge]! + 1;
      }
    }
    return counts;
  }
}

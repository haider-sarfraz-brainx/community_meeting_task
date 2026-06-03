import 'dart:convert';

import 'package:community_task_2/models/review.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('reviews.json', () {
    late List<Review> reviews;

    setUpAll(() async {
      final jsonString =
          await rootBundle.loadString('assets/reviews.json');
      final decoded = json.decode(jsonString) as Map<String, dynamic>;
      final list = decoded['reviews'] as List<dynamic>;
      reviews = list
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList();
    });

    test('loads 108 raw reviews from user list', () {
      expect(reviews.length, 108);
    });

    test('no review has badge assigned yet', () {
      for (final r in reviews) {
        expect(r.badge, isNull);
        expect(r.isCategorized, isFalse);
      }
    });

    test('every review has id and text', () {
      for (final r in reviews) {
        expect(r.id, isNotEmpty);
        expect(r.text, isNotEmpty);
      }
    });

    test('first review matches user list', () {
      expect(
        reviews.first.text,
        'Love the new dashboard. The app froze when I tried to submit a payment though.',
      );
    });
  });
}

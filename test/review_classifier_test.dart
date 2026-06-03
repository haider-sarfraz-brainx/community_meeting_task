import 'package:community_task_2/models/review.dart';
import 'package:community_task_2/services/review_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const classifier = ReviewClassifier();

  group('ReviewClassifier.assignBadge', () {
    test('payment crash maps to high priority', () {
      const text =
          'App crashes every time I try to complete a payment. Completely unusable.';
      final result = classifier.classify(text, rating: 1);
      expect(result.badge, ReviewBadge.highPriorityIssue);
      expect(result.scores.issueSeverity, greaterThanOrEqualTo(2));
    });

    test('login failure maps to high priority', () {
      const text =
          'Cannot log in after the latest update. Password reset also fails.';
      final result = classifier.classify(text, rating: 1);
      expect(result.badge, ReviewBadge.highPriorityIssue);
    });

    test('data loss maps to high priority', () {
      const text = 'Lost all my saved data after syncing. This is unacceptable.';
      final result = classifier.classify(text, rating: 1);
      expect(result.badge, ReviewBadge.highPriorityIssue);
    });

    test('slow images map to regular issue', () {
      const text =
          'Images load slowly on Wi-Fi. Not terrible but annoying daily.';
      final result = classifier.classify(text, rating: 3);
      expect(result.badge, ReviewBadge.regularIssue);
    });

    test('sort bug maps to regular issue', () {
      const text =
          'Sorting by price does not work — list jumps randomly when I scroll.';
      final result = classifier.classify(text, rating: 3);
      expect(result.badge, ReviewBadge.regularIssue);
    });

    test('dark mode request maps to feature request', () {
      const text =
          'Please add a dark mode. The bright white screens hurt at night.';
      final result = classifier.classify(text, rating: 4);
      expect(result.badge, ReviewBadge.featureRequest);
    });

    test('export PDF request maps to feature request', () {
      const text =
          'Missing export to PDF for reports. Competitors already have this.';
      final result = classifier.classify(text, rating: 3);
      expect(result.badge, ReviewBadge.featureRequest);
    });

    test('praise maps to positive', () {
      const text =
          'Love this app! Clean interface and super fast. Best productivity tool.';
      final result = classifier.classify(text, rating: 5);
      expect(result.badge, ReviewBadge.positive);
    });

    test('five star thank you maps to positive', () {
      const text =
          'Five stars! Customer support replied within an hour. Thank you team.';
      final result = classifier.classify(text, rating: 5);
      expect(result.badge, ReviewBadge.positive);
    });

    test('crash dominates praise for high priority', () {
      const text =
          'Love the design but it crashes when I open notifications every single time.';
      final result = classifier.classify(text, rating: 2);
      expect(result.badge, ReviewBadge.highPriorityIssue);
    });
  });

  group('ReviewClassifier.scoreText', () {
    test('critical keywords boost issue severity', () {
      final scores = classifier.scoreText(
        'App crashes on payment',
        rating: 1,
      );
      expect(scores.issueSeverity, greaterThanOrEqualTo(2));
    });

    test('feature keywords boost feature intent', () {
      final scores = classifier.scoreText(
        'Please add Siri shortcuts for common tasks',
        rating: 4,
      );
      expect(scores.featureIntent, greaterThanOrEqualTo(2));
    });
  });
}

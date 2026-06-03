import '../models/review.dart';

class ReviewClassifier {
  const ReviewClassifier();

  static const _criticalKeywords = [
    'crash',
    'crashes',
    'crashed',
    'freeze',
    'frozen',
    'payment',
    'pay ',
    'charged',
    'login',
    'log in',
    'log-in',
    'password',
    'locked out',
    'data loss',
    'lost all',
    'security',
    'white screen',
    "won't open",
    'cannot open',
    "can't open",
    'two-factor',
    '2fa',
    'account',
  ];

  static const _issueKeywords = [
    'bug',
    'broken',
    'fail',
    'fails',
    'failed',
    'error',
    'wrong',
    'slow',
    'late',
    'stale',
    'annoying',
    'hard to',
    'does not work',
    "doesn't work",
    'not work',
    'stuck',
    'loop',
    'reset',
    'offline',
    'widget',
    'timezone',
    'contrast',
    'ads',
    'outdated',
    'upload',
  ];

  static const _featureKeywords = [
    'please add',
    'add ',
    'would love',
    'wish ',
    'missing',
    'need ',
    'integrate',
    'support for',
    'export',
    'dark mode',
    'widget',
    'biometric',
    'language',
    'schedule',
    'siri',
    'ipad',
    'watch',
    'collaborative',
    'cheaper plan',
  ];

  static const _positiveKeywords = [
    'love',
    'great',
    'awesome',
    'fantastic',
    'excellent',
    'best',
    'thank',
    'five stars',
    '5 stars',
    'worth',
    'beautiful',
    'intuitive',
    'reliable',
    'top notch',
    'incredible',
    'solid',
    'helpful',
    'well made',
    'no complaints',
  ];

  static const _breadthKeywords = [
    'every time',
    'always',
    'constantly',
    'since update',
    'everyone',
    'all my',
    'daily',
  ];

  ReviewScores scoreText(String text, {int? rating}) {
    final lower = text.toLowerCase();

    var issueSeverity = _countMatches(lower, _issueKeywords);
    if (_hasAny(lower, _criticalKeywords)) {
      issueSeverity = issueSeverity.clamp(0, 2) + 2;
    }
    issueSeverity = issueSeverity.clamp(0, 3);

    var issueBreadth = _countMatches(lower, _breadthKeywords);
    if (lower.contains('every') || lower.contains('all ')) {
      issueBreadth += 1;
    }
    issueBreadth = issueBreadth.clamp(0, 3);

    var featureIntent = _countMatches(lower, _featureKeywords);
    if (lower.contains('please') && lower.contains('add')) {
      featureIntent += 1;
    }
    featureIntent = featureIntent.clamp(0, 3);

    var positiveSentiment = _countMatches(lower, _positiveKeywords);
    if (rating != null) {
      if (rating >= 4) positiveSentiment += 1;
      if (rating == 5) positiveSentiment += 1;
      if (rating <= 2) positiveSentiment = (positiveSentiment - 1).clamp(0, 3);
    }
    positiveSentiment = positiveSentiment.clamp(0, 3);

    return ReviewScores(
      issueSeverity: issueSeverity,
      issueBreadth: issueBreadth,
      featureIntent: featureIntent,
      positiveSentiment: positiveSentiment,
    );
  }

  ReviewBadge assignBadge(ReviewScores scores, {int? rating, String? text}) {
    final lower = text?.toLowerCase() ?? '';
    final hasCritical = _hasAny(lower, _criticalKeywords);

    if (scores.issueSeverity >= 2 ||
        (scores.issueSeverity >= 1 && hasCritical) ||
        (rating != null && rating <= 2 && scores.issueSeverity >= 1)) {
      return ReviewBadge.highPriorityIssue;
    }

    if (scores.issueSeverity >= 1) {
      return ReviewBadge.regularIssue;
    }

    if (scores.featureIntent >= 2) {
      return ReviewBadge.featureRequest;
    }

    if (scores.positiveSentiment >= 2 ||
        (rating != null && rating >= 4 && scores.issueSeverity == 0)) {
      return ReviewBadge.positive;
    }

    if (scores.featureIntent >= 1) {
      return ReviewBadge.featureRequest;
    }

    if (rating != null && rating <= 2) {
      return ReviewBadge.regularIssue;
    }

    return ReviewBadge.regularIssue;
  }

  ClassifiedReview classify(String text, {int? rating}) {
    final scores = scoreText(text, rating: rating);
    final badge = assignBadge(scores, rating: rating, text: text);
    return ClassifiedReview(scores: scores, badge: badge);
  }

  bool _hasAny(String text, List<String> keywords) {
    for (final k in keywords) {
      if (text.contains(k)) return true;
    }
    return false;
  }

  int _countMatches(String text, List<String> keywords) {
    var count = 0;
    for (final k in keywords) {
      if (text.contains(k)) count++;
    }
    if (count == 0) return 0;
    if (count == 1) return 1;
    if (count == 2) return 2;
    return 3;
  }
}

class ClassifiedReview {
  const ClassifiedReview({required this.scores, required this.badge});

  final ReviewScores scores;
  final ReviewBadge badge;
}

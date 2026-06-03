import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/review.dart';
import 'openai_service.dart';

typedef CategorizationProgress = void Function(int completed, int total);

class ReviewCategorizationService {
  ReviewCategorizationService({OpenAIService? openAI})
      : _openAI = openAI ?? OpenAIService();

  static const _batchSize = 12;

  static const _systemPrompt = '''
You categorize mobile app store reviews for a product team.

Return ONLY valid JSON. Do not include markdown, explanations, or additional text.

Your goal is to identify the single most actionable signal from each review.

## Classification Rules

Assign exactly ONE badge to each review.

Evaluate badges in this order. The first matching category wins.

### 1. highPriorityIssue

Assign when the review describes a critical or blocking problem that prevents normal app usage, causes financial impact, creates security/privacy risk, or causes data loss.

Examples:
- App crashes repeatedly
- Cannot log in or create account
- Payments fail
- Payroll or business operations blocked
- Data loss or corruption
- Security or privacy concerns
- App cannot be opened or used

### 2. regularIssue

Assign when the review describes a bug, performance issue, usability problem, reliability concern, or degraded experience that is not completely blocking.

Examples:
- Slow performance
- Sync issues
- Notifications not working
- UI confusion
- Minor bugs
- Excessive battery usage
- Connectivity problems with workaround

### 3. featureRequest

Assign when the primary intent is requesting new functionality or enhancement and no significant issue is reported.

Examples:
- Dark mode
- Offline support
- Additional integrations
- New export formats
- Better filtering options
- Customization settings

If both a feature request and a bug are mentioned, prefer the issue category.

### 4. positive

Assign when the review primarily expresses satisfaction, praise, recommendation, or gratitude and contains no meaningful issue or request.

Examples:
- Great app
- Love using this product
- Highly recommend
- Five stars

## Mixed Review Resolution

Use these tie-breakers:
- Critical issue + anything else → highPriorityIssue
- Regular issue + feature request → regularIssue
- Regular issue + positive sentiment → regularIssue
- Feature request + positive sentiment → featureRequest
- Positive only → positive

Always choose the most actionable category.

## Scoring

Score each dimension from 0 to 3.

### issueSeverity
0 = no issue
1 = minor inconvenience
2 = significant problem affecting normal usage
3 = critical or blocking issue

### issueBreadth
0 = isolated or unclear impact
1 = affects a single feature
2 = affects multiple workflows
3 = affects most users or core business functionality

### featureIntent
0 = no feature request
1 = weak suggestion
2 = clear feature request
3 = strong or repeated request for enhancement

### positiveSentiment
0 = negative
1 = slightly positive
2 = positive
3 = highly enthusiastic praise

## Rating Inference

Infer rating only when not provided.

General guidance:
1 = extremely dissatisfied
2 = dissatisfied
3 = mixed or neutral
4 = satisfied
5 = highly satisfied

## Rationale

Provide a concise explanation of 5-15 words.

Good examples:
- "App crashes during login preventing account access."
- "User requests dark mode without reporting issues."
- "Positive feedback with no actionable concerns."

## Output Schema

{
  "results": [
    {
      "id": "r001",
      "badge": "highPriorityIssue",
      "scores": {
        "issueSeverity": 3,
        "issueBreadth": 1,
        "featureIntent": 0,
        "positiveSentiment": 0
      },
      "rationale": "App crashes during login preventing access.",
      "rating": 1
    }
  ]
}

Valid badge values:
- highPriorityIssue
- regularIssue
- featureRequest
- positive
''';

  final OpenAIService _openAI;

  bool get isConfigured => _openAI.isConfigured;

  void dispose() => _openAI.dispose();

  Future<List<Review>> categorizeAll(
    List<Review> reviews, {
    CategorizationProgress? onProgress,
  }) async {
    if (!isConfigured) {
      throw OpenAIException(
        'OpenAI API key not configured. Copy .env.example to .env and set OPENAI_API_KEY.',
      );
    }

    final pending = reviews.where((r) => !r.isCategorized).toList();
    if (pending.isEmpty) return reviews;

    final byId = {for (final r in reviews) r.id: r};
    var completed = reviews.length - pending.length;
    final total = reviews.length;

    onProgress?.call(completed, total);

    for (var i = 0; i < pending.length; i += _batchSize) {
      final end = (i + _batchSize < pending.length) ? i + _batchSize : pending.length;
      final batch = pending.sublist(i, end);
      final results = await _categorizeBatch(batch);

      for (final item in results) {
        final id = item['id'] as String?;
        if (id == null || !byId.containsKey(id)) continue;

        final badgeName = item['badge'] as String?;
        final badge = ReviewBadge.fromJson(badgeName);
        if (badge == null) continue;

        final scoresMap = item['scores'] as Map<String, dynamic>?;
        final scores = ReviewScores.fromJson(scoresMap);

        byId[id] = byId[id]!.copyWithCategorization(
          badge: badge,
          scores: scores,
          rationale: item['rationale'] as String?,
          rating: item['rating'] as int?,
        );
        completed++;
        onProgress?.call(completed, total);
      }
    }

    return byId.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  Future<List<Map<String, dynamic>>> _categorizeBatch(List<Review> batch) async {
    final payload = batch
        .map(
          (r) => {
            'id': r.id,
            'text': r.text,
            if (r.rating != null) 'rating': r.rating,
          },
        )
        .toList();

    final userPrompt = json.encode({'reviews': payload});

    final raw = await _openAI.chatCompletion(
      systemPrompt: _systemPrompt,
      userPrompt: userPrompt,
    );

    final parsed = _parseJsonResponse(raw);
    final results = parsed['results'] as List<dynamic>?;
    if (results == null) {
      throw OpenAIException('Response missing "results" array.');
    }

    return results.cast<Map<String, dynamic>>();
  }

  @visibleForTesting
  Map<String, dynamic> parseJsonResponse(String raw) => _parseJsonResponse(raw);

  Map<String, dynamic> _parseJsonResponse(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      text = text.replaceFirst(RegExp(r'^```(?:json)?\s*'), '');
      text = text.replaceFirst(RegExp(r'\s*```$'), '');
    }
    return json.decode(text) as Map<String, dynamic>;
  }
}

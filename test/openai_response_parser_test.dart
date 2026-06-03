import 'package:community_task_2/services/review_categorization_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses JSON wrapped in markdown fences', () {
    final service = ReviewCategorizationService();
    final parsed = service.parseJsonResponse('''
```json
{"results": [{"id": "r001", "badge": "positive"}]}
```
''');
    final results = parsed['results'] as List<dynamic>;
    expect(results.length, 1);
    expect(results.first['id'], 'r001');
  });
}

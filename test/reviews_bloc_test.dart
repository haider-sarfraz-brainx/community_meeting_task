import 'package:bloc_test/bloc_test.dart';
import 'package:community_task_2/bloc/reviews/reviews_bloc.dart';
import 'package:community_task_2/bloc/reviews/reviews_event.dart';
import 'package:community_task_2/bloc/reviews/reviews_state.dart';
import 'package:community_task_2/bloc/reviews/reviews_status.dart';
import 'package:community_task_2/models/review.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sampleReviews = [
    const Review(
      id: 'r001',
      text: 'Great app',
      badge: ReviewBadge.positive,
      categorized: true,
      scores: ReviewScores(
        issueSeverity: 0,
        issueBreadth: 0,
        featureIntent: 0,
        positiveSentiment: 3,
      ),
    ),
    const Review(
      id: 'r002',
      text: 'Please add dark mode',
      badge: ReviewBadge.featureRequest,
      categorized: true,
      scores: ReviewScores(
        issueSeverity: 0,
        issueBreadth: 0,
        featureIntent: 3,
        positiveSentiment: 0,
      ),
    ),
  ];

  blocTest<ReviewsBloc, ReviewsState>(
    'filters reviews by badge',
    build: () => ReviewsBloc(),
    seed:
        () => ReviewsState(
          status: ReviewsStatus.loaded,
          reviews: sampleReviews,
        ),
    act:
        (bloc) => bloc.add(
          const ReviewsBadgeFilterChanged(ReviewBadge.positive),
        ),
    verify: (bloc) {
      expect(bloc.state.selectedBadge, ReviewBadge.positive);
      expect(bloc.state.filteredReviews.length, 1);
      expect(bloc.state.filteredReviews.first.id, 'r001');
    },
  );

  blocTest<ReviewsBloc, ReviewsState>(
    'filters reviews by search query',
    build: () => ReviewsBloc(),
    seed:
        () => ReviewsState(
          status: ReviewsStatus.loaded,
          reviews: sampleReviews,
        ),
    act: (bloc) => bloc.add(const ReviewsSearchChanged('dark')),
    verify: (bloc) {
      expect(bloc.state.searchQuery, 'dark');
      expect(bloc.state.filteredReviews.length, 1);
      expect(bloc.state.filteredReviews.first.id, 'r002');
    },
  );

  blocTest<ReviewsBloc, ReviewsState>(
    'toggles badge filter off when same badge selected',
    build: () => ReviewsBloc(),
    seed:
        () => ReviewsState(
          status: ReviewsStatus.loaded,
          reviews: sampleReviews,
          selectedBadge: ReviewBadge.positive,
        ),
    act:
        (bloc) => bloc.add(
          const ReviewsBadgeFilterChanged(ReviewBadge.positive),
        ),
    verify: (bloc) {
      expect(bloc.state.selectedBadge, isNull);
      expect(bloc.state.filteredReviews.length, 2);
    },
  );
}

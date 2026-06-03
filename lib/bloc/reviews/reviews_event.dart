import 'package:equatable/equatable.dart';

import '../../models/review.dart';

sealed class ReviewsEvent extends Equatable {
  const ReviewsEvent();

  @override
  List<Object?> get props => [];
}

final class ReviewsLoadRequested extends ReviewsEvent {
  const ReviewsLoadRequested();
}

final class ReviewsSearchChanged extends ReviewsEvent {
  const ReviewsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ReviewsBadgeFilterChanged extends ReviewsEvent {
  const ReviewsBadgeFilterChanged(this.badge);

  final ReviewBadge? badge;

  @override
  List<Object?> get props => [badge];
}

final class ReviewsAnalyzeRequested extends ReviewsEvent {
  const ReviewsAnalyzeRequested();
}

final class ReviewsFeedbackConsumed extends ReviewsEvent {
  const ReviewsFeedbackConsumed();
}

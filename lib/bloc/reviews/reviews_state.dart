import 'package:equatable/equatable.dart';

import '../../data/review_repository.dart';
import '../../models/review.dart';
import 'reviews_status.dart';

class ReviewsState extends Equatable {
  const ReviewsState({
    this.status = ReviewsStatus.initial,
    this.reviews = const [],
    this.loadError,
    this.selectedBadge,
    this.searchQuery = '',
    this.analyzeCompleted = 0,
    this.analyzeTotal = 0,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  static final _repository = ReviewRepository();

  final ReviewsStatus status;
  final List<Review> reviews;
  final String? loadError;
  final ReviewBadge? selectedBadge;
  final String searchQuery;
  final int analyzeCompleted;
  final int analyzeTotal;
  final String? feedbackMessage;
  final bool feedbackIsError;

  bool get isLoading => status == ReviewsStatus.loading;
  bool get isAnalyzing => status == ReviewsStatus.analyzing;
  bool get hasLoadError => status == ReviewsStatus.failure && loadError != null;
  bool get hasCategorized => _repository.categorized(reviews).isNotEmpty;
  int get uncategorizedCount => _repository.uncategorized(reviews).length;
  Map<ReviewBadge, int> get badgeCounts => _repository.countByBadge(reviews);

  List<Review> get filteredReviews {
    var list = reviews;
    if (selectedBadge != null) {
      list = list.where((r) => r.effectiveBadge == selectedBadge).toList();
    }
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list
          .where(
            (r) =>
                r.text.toLowerCase().contains(q) ||
                (r.author?.toLowerCase().contains(q) ?? false) ||
                (r.rationale?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }
    return list;
  }

  ReviewsState copyWith({
    ReviewsStatus? status,
    List<Review>? reviews,
    String? loadError,
    bool clearLoadError = false,
    ReviewBadge? selectedBadge,
    bool clearSelectedBadge = false,
    String? searchQuery,
    int? analyzeCompleted,
    int? analyzeTotal,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
  }) {
    return ReviewsState(
      status: status ?? this.status,
      reviews: reviews ?? this.reviews,
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      selectedBadge:
          clearSelectedBadge ? null : (selectedBadge ?? this.selectedBadge),
      searchQuery: searchQuery ?? this.searchQuery,
      analyzeCompleted: analyzeCompleted ?? this.analyzeCompleted,
      analyzeTotal: analyzeTotal ?? this.analyzeTotal,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
    );
  }

  @override
  List<Object?> get props => [
        status,
        reviews,
        loadError,
        selectedBadge,
        searchQuery,
        analyzeCompleted,
        analyzeTotal,
        feedbackMessage,
        feedbackIsError,
      ];
}

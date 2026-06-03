import 'package:flutter_bloc/flutter_bloc.dart';

import '../../config/env_config.dart';
import '../../data/review_repository.dart';
import '../../models/review.dart';
import '../../services/openai_service.dart';
import '../../services/review_categorization_service.dart';
import 'reviews_event.dart';
import 'reviews_state.dart';
import 'reviews_status.dart';

class ReviewsBloc extends Bloc<ReviewsEvent, ReviewsState> {
  ReviewsBloc({
    ReviewRepository? repository,
    ReviewCategorizationService? categorizationService,
  })  : _repository = repository ?? ReviewRepository(),
        _categorizationService =
            categorizationService ?? ReviewCategorizationService(),
        super(const ReviewsState()) {
    on<ReviewsLoadRequested>(_onLoadRequested);
    on<ReviewsSearchChanged>(_onSearchChanged);
    on<ReviewsBadgeFilterChanged>(_onBadgeFilterChanged);
    on<ReviewsAnalyzeRequested>(_onAnalyzeRequested);
    on<ReviewsFeedbackConsumed>(_onFeedbackConsumed);
  }

  final ReviewRepository _repository;
  final ReviewCategorizationService _categorizationService;

  Future<void> _onLoadRequested(
    ReviewsLoadRequested event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ReviewsStatus.loading,
        clearLoadError: true,
      ),
    );

    try {
      final reviews = await _repository.loadReviews();
      emit(
        state.copyWith(
          status: ReviewsStatus.loaded,
          reviews: reviews,
          clearLoadError: true,
          analyzeTotal: reviews.length,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ReviewsStatus.failure,
          loadError: e.toString(),
        ),
      );
    }
  }

  void _onSearchChanged(
    ReviewsSearchChanged event,
    Emitter<ReviewsState> emit,
  ) {
    if (state.status == ReviewsStatus.initial ||
        state.status == ReviewsStatus.loading) {
      return;
    }
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onBadgeFilterChanged(
    ReviewsBadgeFilterChanged event,
    Emitter<ReviewsState> emit,
  ) {
    if (state.status != ReviewsStatus.loaded &&
        state.status != ReviewsStatus.analyzing) {
      return;
    }

    final ReviewBadge? next;
    if (event.badge == null) {
      next = null;
    } else {
      next = state.selectedBadge == event.badge ? null : event.badge;
    }
    emit(
      state.copyWith(
        selectedBadge: next,
        clearSelectedBadge: next == null,
      ),
    );
  }

  Future<void> _onAnalyzeRequested(
    ReviewsAnalyzeRequested event,
    Emitter<ReviewsState> emit,
  ) async {
    if (!EnvConfig.hasOpenAiKey) {
      emit(
        state.copyWith(
          feedbackMessage:
              'Add OPENAI_API_KEY to your .env file, then restart the app.',
          feedbackIsError: true,
        ),
      );
      return;
    }

    if (state.isAnalyzing) return;

    emit(
      state.copyWith(
        status: ReviewsStatus.analyzing,
        analyzeCompleted: 0,
        analyzeTotal: state.reviews.length,
        clearFeedback: true,
      ),
    );

    try {
      final updated = await _categorizationService.categorizeAll(
        state.reviews,
        onProgress: (completed, total) {
          emit(
            state.copyWith(
              status: ReviewsStatus.analyzing,
              analyzeCompleted: completed,
              analyzeTotal: total,
            ),
          );
        },
      );

      emit(
        state.copyWith(
          status: ReviewsStatus.loaded,
          reviews: updated,
          analyzeCompleted: updated.length,
          analyzeTotal: updated.length,
          feedbackMessage: 'Categorization complete.',
          feedbackIsError: false,
        ),
      );
    } on OpenAIException catch (e) {
      emit(
        state.copyWith(
          status: ReviewsStatus.loaded,
          feedbackMessage: e.message,
          feedbackIsError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ReviewsStatus.loaded,
          feedbackMessage: 'Analysis failed: $e',
          feedbackIsError: true,
        ),
      );
    }
  }

  void _onFeedbackConsumed(
    ReviewsFeedbackConsumed event,
    Emitter<ReviewsState> emit,
  ) {
    emit(state.copyWith(clearFeedback: true));
  }

  @override
  Future<void> close() {
    _categorizationService.dispose();
    return super.close();
  }
}

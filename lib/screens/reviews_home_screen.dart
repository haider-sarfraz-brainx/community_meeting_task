import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/reviews/reviews_bloc.dart';
import '../bloc/reviews/reviews_event.dart';
import '../bloc/reviews/reviews_state.dart';
import '../config/env_config.dart';
import '../models/review.dart';
import '../widgets/review_badge_chip.dart';
import '../widgets/review_list_tile.dart';

class ReviewsHomeScreen extends StatelessWidget {
  const ReviewsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReviewsBloc, ReviewsState>(
      listenWhen: (prev, curr) =>
          curr.feedbackMessage != null &&
          curr.feedbackMessage != prev.feedbackMessage,
      listener: (context, state) {
        final message = state.feedbackMessage;
        if (message == null) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor:
                state.feedbackIsError
                    ? Theme.of(context).colorScheme.error
                    : null,
          ),
        );
        context.read<ReviewsBloc>().add(const ReviewsFeedbackConsumed());
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Store Review Triage'),
            backgroundColor:
                Theme.of(context).colorScheme.inversePrimary,
            actions: [
              if (state.isAnalyzing)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.auto_awesome),
                  tooltip: 'Analyze with OpenAI',
                  onPressed:
                      state.isLoading
                          ? null
                          : () => context.read<ReviewsBloc>().add(
                                const ReviewsAnalyzeRequested(),
                              ),
                ),
            ],
          ),
          body: _ReviewsBody(state: state),
        );
      },
    );
  }
}

class _ReviewsBody extends StatelessWidget {
  const _ReviewsBody({required this.state});

  final ReviewsState state;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.hasLoadError) {
      return Center(child: Text('Failed to load reviews: ${state.loadError}'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!state.hasCategorized && !state.isAnalyzing)
          MaterialBanner(
            padding: const EdgeInsets.all(16),
            content: Text(
              EnvConfig.hasOpenAiKey
                  ? '${state.uncategorizedCount} reviews ready. Tap the sparkle icon to analyze with gpt-4.1-mini.'
                  : '${state.uncategorizedCount} reviews loaded. Add OPENAI_API_KEY to .env and restart.',
            ),
            leading: const Icon(Icons.info_outline),
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            actions: [
              if (EnvConfig.hasOpenAiKey)
                TextButton(
                  onPressed:
                      () => context.read<ReviewsBloc>().add(
                            const ReviewsAnalyzeRequested(),
                          ),
                  child: const Text('Analyze now'),
                ),
            ],
          ),
        if (state.isAnalyzing) ...[
          LinearProgressIndicator(
            value:
                state.analyzeTotal > 0
                    ? state.analyzeCompleted / state.analyzeTotal
                    : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Analyzing ${state.analyzeCompleted} / ${state.analyzeTotal} with gpt-4.1-mini…',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search reviews...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged:
                (query) => context.read<ReviewsBloc>().add(
                      ReviewsSearchChanged(query),
                    ),
          ),
        ),
        if (state.hasCategorized) ...[
          const SizedBox(height: 12),
          _BadgeFilterRow(state: state),
        ],
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '${state.filteredReviews.length} review${state.filteredReviews.length == 1 ? '' : 's'}'
            '${state.hasCategorized ? '' : ' (uncategorized)'}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child:
              state.filteredReviews.isEmpty
                  ? const Center(
                      child: Text('No reviews match your filters.'),
                    )
                  : ListView.builder(
                    itemCount: state.filteredReviews.length,
                    itemBuilder: (context, index) {
                      return ReviewListTile(
                        review: state.filteredReviews[index],
                      );
                    },
                  ),
        ),
      ],
    );
  }
}

class _BadgeFilterRow extends StatelessWidget {
  const _BadgeFilterRow({required this.state});

  final ReviewsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReviewsBloc>();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text('All (${state.reviews.length})'),
              selected: state.selectedBadge == null,
              onSelected:
                  (_) => bloc.add(const ReviewsBadgeFilterChanged(null)),
            ),
          ),
          for (final badge in ReviewBadge.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ReviewBadgeChip(
                badge: badge,
                count: state.badgeCounts[badge] ?? 0,
                selected: state.selectedBadge == badge,
                onTap:
                    () => bloc.add(ReviewsBadgeFilterChanged(badge)),
              ),
            ),
        ],
      ),
    );
  }
}

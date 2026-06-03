import 'package:community_task_2/bloc/reviews/reviews_bloc.dart';
import 'package:community_task_2/bloc/reviews/reviews_state.dart';
import 'package:community_task_2/bloc/reviews/reviews_status.dart';
import 'package:community_task_2/screens/reviews_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows app title when loaded', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create:
              (_) => ReviewsBloc()
                ..emit(const ReviewsState(status: ReviewsStatus.loaded)),
          child: const ReviewsHomeScreen(),
        ),
      ),
    );

    expect(find.text('Store Review Triage'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'bloc/reviews/reviews_bloc.dart';
import 'bloc/reviews/reviews_event.dart';
import 'data/review_repository.dart';
import 'screens/reviews_home_screen.dart';
import 'services/review_categorization_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(const ReviewTriageApp());
}

class ReviewTriageApp extends StatelessWidget {
  const ReviewTriageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Store Review Triage',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create:
            (_) => ReviewsBloc(
              repository: ReviewRepository(),
              categorizationService: ReviewCategorizationService(),
            )..add(const ReviewsLoadRequested()),
        child: const ReviewsHomeScreen(),
      ),
    );
  }
}

import 'package:community_task/widgets/panel_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/brief_provider.dart';
import 'result_screen.dart';
import '../utils/app_mixin.dart';

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> with AppMixin {
  final _controllers = <String, TextEditingController>{};

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(BriefProvider vm, String question) {
    return _controllers.putIfAbsent(question, () {
      final c = TextEditingController(text: vm.questionAnswers[question] ?? '');
      c.addListener(() => vm.setAnswer(question, c.text));
      return c;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Answer Questions')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer<BriefProvider>(
            builder: (context, vm, _) {
              final questions = vm.questions;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Provide answers for the questions below. '
                    'Only answered items will be sent back as clarifications.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (vm.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      vm.error!,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton(
                        onPressed: vm.loading
                            ? null
                            : () async {
                                await vm.regenerateWithAnswers();
                                if (!context.mounted) return;
                                if (vm.hasQuestions) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Still missing info (${vm.questions.length} questions). Please answer more.',
                                      ),
                                    ),
                                  );
                                } else if (vm.resultJson != null) {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => const ResultScreen(),
                                    ),
                                  );
                                }
                              },
                        child: vm.loading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Regenerate with answers'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          for (final c in _controllers.values) {
                            c.clear();
                          }
                        },
                        child: const Text('Clear answers'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Panel(
                      title: 'Questions',
                      child: questions.isEmpty
                          ? const Text('No questions were generated.')
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final q in questions) ...[
                                  Text(
                                    q,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _controllerFor(vm, q),
                                    minLines: 2,
                                    maxLines: 6,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      hintText: 'Type answer here (optional)',
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ],
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}


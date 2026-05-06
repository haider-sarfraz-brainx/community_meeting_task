import 'package:community_task/widgets/panel_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/brief_provider.dart';
import 'questions_screen.dart';
import 'result_screen.dart';
import '../utils/app_mixin.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AppMixin {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PMO Brief → Dev Tasks'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer<BriefProvider>(
            builder: (context, vm, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: vm.loading ? null : vm.pickBriefFile,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Select .txt brief'),
                      ),
                      FilledButton(
                        onPressed: vm.loading || vm.briefText == null
                            ? null
                            : () async {
                                await vm.generate();
                                if (!context.mounted) return;

                                if (vm.hasQuestions) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const QuestionsScreen(),
                                    ),
                                  );
                                } else if (vm.resultJson != null) {
                                  Navigator.of(context).push(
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
                            : const Text('Generate breakdown'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (vm.fileName != null)
                    Text(
                      'Selected: ${vm.fileName}',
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
                  Expanded(
                    child: Panel(
                      title: 'Brief preview',
                      child: vm.briefPreview == null
                          ? const Text('No file selected.')
                          : SelectableText(vm.briefPreview!),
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

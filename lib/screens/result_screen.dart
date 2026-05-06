import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/brief_provider.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BriefProvider>();
    final json = vm.resultJson ?? const <String, dynamic>{};

    final featureTitle = (json['feature_title'] as String?)?.trim();
    final summary = (json['summary'] as String?)?.trim();
    final tasks = (json['tasks'] is List) ? (json['tasks'] as List) : const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Breakdown Result')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              Text(
                featureTitle?.isNotEmpty == true ? featureTitle! : 'Feature',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              if (summary?.isNotEmpty == true)
                Text(
                  summary!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              const SizedBox(height: 16),
              Text('Tasks', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (tasks.isEmpty)
                const Text('No tasks generated.')
              else
                for (final t in tasks)
                  if (t is Map<String, dynamic>) _TaskCard(task: t),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task});

  final Map<String, dynamic> task;

  @override
  Widget build(BuildContext context) {
    final title = (task['title'] as String?)?.trim() ?? 'Task';
    final desc = (task['description'] as String?)?.trim();
    final type = (task['type'] as String?)?.trim();
    final priority = (task['priority'] as String?)?.trim();
    final ac = (task['acceptance_criteria'] is List)
        ? (task['acceptance_criteria'] as List).whereType<String>().toList()
        : const <String>[];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (priority != null && priority.isNotEmpty)
                  _Chip(text: priority),
                if (type != null && type.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _Chip(text: type),
                ],
              ],
            ),
            if (desc != null && desc.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(desc),
            ],
            if (ac.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Acceptance criteria',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              for (final item in ac)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• '),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}


import 'package:flutter/material.dart';

class Panel extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  const Panel({
    required this.title,
    required this.child,
    this.trailing,
  });



  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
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
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(child: child),
            ),
          ],
        ),
      ),
    );
  }
}
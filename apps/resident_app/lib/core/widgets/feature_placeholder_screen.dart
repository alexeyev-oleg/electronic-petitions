import 'package:flutter/material.dart';
import '../../app/theme/design_tokens.dart';

class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.lg),
          child: Text(
            '$title module will be implemented in the next mobile milestones.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

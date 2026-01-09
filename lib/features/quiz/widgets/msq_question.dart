import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';

class MsqQuestionWidget extends StatelessWidget {
  const MsqQuestionWidget({
    super.key,
    required this.question,
    required this.selectedIndices,
    required this.onToggle,
    required this.submitted,
  });

  final MsqQuestion question;
  final Set<int> selectedIndices;
  final ValueChanged<int> onToggle;
  final bool submitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.prompt, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        ...question.options.asMap().entries.map((entry) {
          final index = entry.key;
          final label = entry.value;
          final checked = selectedIndices.contains(index);
          return CheckboxListTile(
            value: checked,
            onChanged: submitted ? null : (_) => onToggle(index),
            title: Text(label),
            controlAffinity: ListTileControlAffinity.leading,
          );
        }),
      ],
    );
  }
}

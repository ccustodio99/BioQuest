import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';

class McqQuestionWidget extends StatelessWidget {
  const McqQuestionWidget({
    super.key,
    required this.question,
    required this.selectedIndex,
    required this.onSelect,
    required this.submitted,
    required this.hiddenOptions,
  });

  final McqQuestion question;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final bool submitted;
  final Set<int> hiddenOptions;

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
          if (hiddenOptions.contains(index)) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: RadioListTile<int>(
              value: index,
              groupValue: selectedIndex,
              title: Text(label),
              onChanged: submitted ? null : (_) => onSelect(index),
            ),
          );
        }),
      ],
    );
  }
}

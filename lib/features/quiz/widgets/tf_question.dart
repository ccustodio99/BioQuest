import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';

class TfQuestionWidget extends StatelessWidget {
  const TfQuestionWidget({
    super.key,
    required this.question,
    required this.selectedValue,
    required this.onSelect,
    required this.submitted,
  });

  final TfQuestion question;
  final bool? selectedValue;
  final ValueChanged<bool> onSelect;
  final bool submitted;

  @override
  Widget build(BuildContext context) {
    Widget buildButton(bool value, String label) {
      final isSelected = selectedValue == value;
      return ElevatedButton(
        onPressed: submitted ? null : () => onSelect(value),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected
              ? Theme.of(context).colorScheme.primary
              : null,
        ),
        child: Text(label),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.prompt, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: buildButton(true, 'True')),
            const SizedBox(width: 12),
            Expanded(child: buildButton(false, 'False')),
          ],
        ),
      ],
    );
  }
}

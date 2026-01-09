import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/shared/theme/app_theme.dart';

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
    final correctValue = question.answerBool;
    final showFeedback = submitted && selectedValue != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.prompt, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _BooleanOption(
                context,
                value: true,
                label: 'True',
                selected: selectedValue == true,
                correct: showFeedback && correctValue,
                submitted: submitted,
                onTap: () => onSelect(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BooleanOption(
                context,
                value: false,
                label: 'False',
                selected: selectedValue == false,
                correct: showFeedback && !correctValue,
                submitted: submitted,
                onTap: () => onSelect(false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _BooleanOption(
    BuildContext context, {
    required String label,
    required bool value,
    required bool selected,
    required bool correct,
    required bool submitted,
    required VoidCallback onTap,
  }) {
    final gradient = correct
        ? AppTheme.candyPulseGradient
        : (selected ? AppTheme.worldInfoGradient : null);

    return InkWell(
      onTap: submitted ? null : onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: gradient,
          color: gradient == null ? Colors.white12 : null,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white24),
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

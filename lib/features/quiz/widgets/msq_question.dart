import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/shared/theme/app_theme.dart';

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
    final expected = question.answerIndices.toSet();
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question.prompt,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: colorScheme.onSurface),
        ),
        const SizedBox(height: 16),
        ...question.options.asMap().entries.map((entry) {
          final index = entry.key;
          final label = entry.value;
          final selected = selectedIndices.contains(index);
          final correctOption = expected.contains(index);
          return _OptionTile(
            context,
            label: label,
            selected: selected,
            correctOption: correctOption,
            submitted: submitted,
            onTap: () => onToggle(index),
          );
        }),
      ],
    );
  }

  Widget _OptionTile(
    BuildContext context, {
    required String label,
    required bool selected,
    required bool correctOption,
    required bool submitted,
    required VoidCallback onTap,
  }) {
    final showCorrect = submitted && correctOption;
    final showWrong = submitted && selected && !correctOption;
    final gradient = showCorrect
        ? AppTheme.candyPulseGradient
        : selected
        ? AppTheme.worldInfoGradient
        : null;

    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: submitted ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null
                ? colorScheme.surfaceVariant.withOpacity(0.7)
                : null,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colorScheme.onSurface.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? (showWrong ? Icons.close : Icons.check_box)
                    : Icons.check_box_outline_blank,
                color: showWrong
                    ? Colors.redAccent
                    : (showCorrect
                          ? Colors.greenAccent
                          : colorScheme.onSurfaceVariant),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: gradient == null
                        ? colorScheme.onSurface
                        : Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

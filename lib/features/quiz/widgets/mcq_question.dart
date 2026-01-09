import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/shared/theme/app_theme.dart';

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
          if (hiddenOptions.contains(index)) {
            return const SizedBox.shrink();
          }
          return _OptionTile(
            context,
            label: entry.value,
            selected: selectedIndex == index,
            correct: index == question.answerIndex,
            submitted: submitted,
            onTap: () => onSelect(index),
          );
        }),
      ],
    );
  }

  Widget _OptionTile(
    BuildContext context, {
    required String label,
    required bool selected,
    required bool correct,
    required bool submitted,
    required VoidCallback onTap,
  }) {
    final showCorrect = submitted && correct;
    final showWrong = submitted && selected && !correct;
    final gradient = showCorrect
        ? AppTheme.candyPulseGradient
        : selected
        ? AppTheme.worldInfoGradient
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: submitted ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null ? Colors.white12 : null,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            children: [
              Icon(
                showCorrect
                    ? Icons.check_circle
                    : (showWrong
                          ? Icons.highlight_off
                          : Icons.radio_button_unchecked),
                color: showWrong
                    ? Colors.redAccent
                    : (showCorrect ? Colors.greenAccent : Colors.white70),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

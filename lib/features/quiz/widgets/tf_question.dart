import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/shake_effect.dart';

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
    final showWrong = submitted && selected && !correct;
    final showSelected = selected && !submitted;
    final gradient = correct
        ? AppTheme.unlockedStationGradient
        : showWrong
        ? const LinearGradient(colors: [Color(0xFFFF9A8A), Color(0xFFFF6B6B)])
        : (showSelected ? AppTheme.worldInfoGradient : null);
    final colorScheme = Theme.of(context).colorScheme;
    final borderColor = correct
        ? const Color(0xFF7CF3D8)
        : showWrong
        ? const Color(0xFFFF6B6B)
        : (showSelected
              ? Colors.white.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.2));
    final borderWidth = showSelected || correct || showWrong ? 1.6 : 1.1;
    final icon = correct
        ? Icons.check_circle
        : showWrong
        ? Icons.cancel
        : (showSelected ? Icons.check_circle : Icons.circle_outlined);
    final iconColor = correct || showWrong || showSelected
        ? Colors.white
        : colorScheme.onSurfaceVariant;
    final boxShadows = correct
        ? [
            BoxShadow(
              color: const Color(0xFF7CF3D8).withValues(alpha: 0.45),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ]
        : showWrong
        ? [
            BoxShadow(
              color: const Color(0xFFFF6B6B).withValues(alpha: 0.45),
              blurRadius: 16,
            ),
          ]
        : (showSelected
              ? [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null);

    return ShakeEffect(
      shake: showWrong,
      child: InkWell(
        onTap: submitted ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null
                ? colorScheme.surfaceContainerHighest
                : null,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: boxShadows,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 10),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: gradient == null
                      ? colorScheme.onSurface
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

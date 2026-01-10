import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/shake_effect.dart';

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
    final showSelected = selected && !submitted;
    final gradient = showCorrect
        ? AppTheme.unlockedStationGradient
        : showWrong
        ? const LinearGradient(colors: [Color(0xFFFF9A8A), Color(0xFFFF6B6B)])
        : (showSelected ? AppTheme.worldInfoGradient : null);

    final colorScheme = Theme.of(context).colorScheme;
    final borderColor = showCorrect
        ? const Color(0xFF7CF3D8)
        : showWrong
        ? const Color(0xFFFF6B6B)
        : (showSelected
              ? Colors.white.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.2));
    final borderWidth = showSelected || showCorrect || showWrong ? 1.6 : 1.1;
    final icon = showCorrect
        ? Icons.check_circle
        : (showWrong
              ? Icons.cancel
              : (selected ? Icons.check_box : Icons.check_box_outline_blank));
    final iconColor = showCorrect || showWrong || selected
        ? Colors.white
        : colorScheme.onSurfaceVariant;
    final boxShadows = showCorrect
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
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ShakeEffect(
        shake: showWrong,
        child: InkWell(
          onTap: submitted ? null : onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              gradient: gradient,
              color: gradient == null
                  ? colorScheme.surfaceContainerHighest
                  : null,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: borderWidth),
              boxShadow: boxShadows,
            ),
            child: Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: gradient == null
                          ? colorScheme.onSurface
                          : Colors.white,
                      fontWeight: showSelected || showCorrect
                          ? FontWeight.w600
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

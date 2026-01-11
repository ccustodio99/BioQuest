import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/quiz/widgets/candy_answer_button.dart';

class McqQuestionWidget extends StatelessWidget {
  const McqQuestionWidget({
    super.key,
    required this.question,
    required this.selectedIndex,
    required this.onSelect,
    required this.submitted,
    required this.hiddenOptions,
    required this.questionStyle,
    required this.answerStyle,
    required this.reduceMotion,
  });

  final McqQuestion question;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final bool submitted;
  final Set<int> hiddenOptions;
  final TextStyle questionStyle;
  final TextStyle answerStyle;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.prompt, style: questionStyle),
        const SizedBox(height: 16),
        ...question.options.asMap().entries.map((entry) {
          final index = entry.key;
          if (hiddenOptions.contains(index)) {
            return const SizedBox.shrink();
          }
          final selected = selectedIndex == index;
          final correct = index == question.answerIndex;
          final showWrong = submitted && selected && !correct;
          return CandyAnswerButton(
            label: entry.value,
            textStyle: answerStyle,
            iconStyle: AnswerIconStyle.radio,
            selected: selected,
            correct: correct,
            submitted: submitted,
            shake: showWrong,
            reduceMotion: reduceMotion,
            onTap: submitted ? null : () => onSelect(index),
          );
        }),
      ],
    );
  }
}

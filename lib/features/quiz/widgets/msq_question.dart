import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/quiz/widgets/candy_answer_button.dart';

class MsqQuestionWidget extends StatelessWidget {
  const MsqQuestionWidget({
    super.key,
    required this.question,
    required this.selectedIndices,
    required this.onToggle,
    required this.submitted,
    required this.questionStyle,
    required this.answerStyle,
    required this.reduceMotion,
  });

  final MsqQuestion question;
  final Set<int> selectedIndices;
  final ValueChanged<int> onToggle;
  final bool submitted;
  final TextStyle questionStyle;
  final TextStyle answerStyle;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final expected = question.answerIndices.toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.prompt, style: questionStyle),
        const SizedBox(height: 16),
        ...question.options.asMap().entries.map((entry) {
          final index = entry.key;
          final selected = selectedIndices.contains(index);
          final correctOption = expected.contains(index);
          final showWrong = submitted && selected && !correctOption;
          return CandyAnswerButton(
            label: entry.value,
            textStyle: answerStyle,
            iconStyle: AnswerIconStyle.checkbox,
            selected: selected,
            correct: correctOption,
            submitted: submitted,
            shake: showWrong,
            reduceMotion: reduceMotion,
            onTap: submitted ? null : () => onToggle(index),
          );
        }),
      ],
    );
  }
}

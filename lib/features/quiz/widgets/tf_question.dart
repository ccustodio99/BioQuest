import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/quiz/widgets/candy_answer_button.dart';

class TfQuestionWidget extends StatelessWidget {
  const TfQuestionWidget({
    super.key,
    required this.question,
    required this.selectedValue,
    required this.onSelect,
    required this.submitted,
    required this.questionStyle,
    required this.answerStyle,
    required this.reduceMotion,
  });

  final TfQuestion question;
  final bool? selectedValue;
  final ValueChanged<bool> onSelect;
  final bool submitted;
  final TextStyle questionStyle;
  final TextStyle answerStyle;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final correctValue = question.answerBool;
    final trueWrong = submitted && selectedValue == true && !correctValue;
    final falseWrong = submitted && selectedValue == false && correctValue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.prompt, style: questionStyle),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: CandyAnswerButton(
                label: 'True',
                textStyle: answerStyle,
                iconStyle: AnswerIconStyle.toggle,
                selected: selectedValue == true,
                correct: correctValue,
                submitted: submitted,
                shake: trueWrong,
                reduceMotion: reduceMotion,
                onTap: submitted ? null : () => onSelect(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CandyAnswerButton(
                label: 'False',
                textStyle: answerStyle,
                iconStyle: AnswerIconStyle.toggle,
                selected: selectedValue == false,
                correct: !correctValue,
                submitted: submitted,
                shake: falseWrong,
                reduceMotion: reduceMotion,
                onTap: submitted ? null : () => onSelect(false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

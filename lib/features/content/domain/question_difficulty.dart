enum QuestionDifficulty { easy, medium, hard }

extension QuestionDifficultyParsing on QuestionDifficulty {
  static QuestionDifficulty parse(String raw) {
    switch (raw.toLowerCase()) {
      case 'easy':
        return QuestionDifficulty.easy;
      case 'medium':
        return QuestionDifficulty.medium;
      case 'hard':
        return QuestionDifficulty.hard;
    }

    throw FormatException('Unknown difficulty "$raw".');
  }
}

extension QuestionDifficultyLabel on QuestionDifficulty {
  String get label => name;
}

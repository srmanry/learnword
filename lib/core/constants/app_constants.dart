class AppConstants {
  static const int wordsPerLesson = 10;
  static const int maxHearts = 5;
  static const int heartRefillMinutes = 30;
  static const int xpPerCorrectAnswer = 10;
  static const int xpPerLesson = 50;
  static const int xpPerLevel = 100;
  static const int coinsPerLesson = 20;
  static const int coinsPerPerfectLesson = 50;
  static const int dailyGoalDefault = 10;

  // Word mastery thresholds
  static const int masteryLevelNew = 0;
  static const int masteryLevelLearning = 1;
  static const int masteryLevelPracticed = 2;
  static const int masteryLevelRemembered = 3;
  static const int masteryLevelMastered = 5;

  // Spaced repetition intervals (hours)
  static const List<int> reviewIntervals = [1, 4, 12, 24, 72, 168, 336];
}

enum WordState { newWord, learning, practiced, remembered, mastered }

extension WordStateExtension on WordState {
  String get label => switch (this) {
    WordState.newWord => 'নতুন',
    WordState.learning => 'শিখছেন',
    WordState.practiced => 'অনুশীলন',
    WordState.remembered => 'মনে আছে',
    WordState.mastered => 'আয়ত্ত',
  };

  String get labelEn => switch (this) {
    WordState.newWord => 'New',
    WordState.learning => 'Learning',
    WordState.practiced => 'Practiced',
    WordState.remembered => 'Remembered',
    WordState.mastered => 'Mastered',
  };
}

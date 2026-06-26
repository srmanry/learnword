import '../../core/constants/app_constants.dart';

class SpacedRepetition {
  static DateTime nextReviewTime(int correctCount, int wrongCount) {
    final score = (correctCount - wrongCount).clamp(0, AppConstants.reviewIntervals.length - 1);
    final hours = AppConstants.reviewIntervals[score];
    return DateTime.now().add(Duration(hours: hours));
  }

  static WordState getWordState(int correctCount) {
    if (correctCount == 0) return WordState.newWord;
    if (correctCount < 2) return WordState.learning;
    if (correctCount < 3) return WordState.practiced;
    if (correctCount < 5) return WordState.remembered;
    return WordState.mastered;
  }

  static bool isDueForReview(DateTime? nextReview) {
    if (nextReview == null) return true;
    return DateTime.now().isAfter(nextReview);
  }
}

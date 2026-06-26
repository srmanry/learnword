import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static final ProgressService _instance = ProgressService._();
  factory ProgressService() => _instance;
  ProgressService._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ━━━ XP & Level ━━━
  int get xp => _prefs.getInt('xp') ?? 0;
  int get level => (xp / 100).floor() + 1;
  double get levelProgress => (xp % 100) / 100;
  int get xpToNextLevel => 100 - (xp % 100);

  Future<void> addXp(int amount) async {
    await _prefs.setInt('xp', xp + amount);
    await _updateStreak();
  }

  // ━━━ Hearts ━━━
  int get hearts => _prefs.getInt('hearts') ?? 5;
  String get heartsRefillTime => _prefs.getString('hearts_refill') ?? '';

  Future<void> loseHeart() async {
    final h = hearts;
    if (h > 0) {
      await _prefs.setInt('hearts', h - 1);
      if (h - 1 == 0) {
        final refill = DateTime.now().add(const Duration(minutes: 30));
        await _prefs.setString('hearts_refill', refill.toIso8601String());
      }
    }
  }

  Future<void> refillHearts() async {
    await _prefs.setInt('hearts', 5);
    await _prefs.remove('hearts_refill');
  }

  Future<void> checkHeartRefill() async {
    final refillStr = heartsRefillTime;
    if (refillStr.isEmpty) return;
    final refill = DateTime.parse(refillStr);
    if (DateTime.now().isAfter(refill)) {
      await refillHearts();
    }
  }

  // ━━━ Streak ━━━
  int get streak => _prefs.getInt('streak') ?? 0;
  String get lastStudyDate => _prefs.getString('last_study_date') ?? '';

  Future<void> _updateStreak() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final last = lastStudyDate;
    if (last == today) return;

    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);

    if (last == yesterday) {
      await _prefs.setInt('streak', streak + 1);
    } else {
      await _prefs.setInt('streak', 1);
    }
    await _prefs.setString('last_study_date', today);

    // Track study date for heatmap
    final dates = studyDates..add(today);
    await _prefs.setStringList('study_dates', dates.toList());
  }

  // ━━━ Lesson Progress ━━━
  Set<String> get completedLessons {
    final list = _prefs.getStringList('completed_lessons');
    return list?.toSet() ?? {};
  }

  bool isLessonCompleted(String lessonKey) =>
      completedLessons.contains(lessonKey);

  Future<void> completeLesson(String lessonKey) async {
    final set = completedLessons..add(lessonKey);
    await _prefs.setStringList('completed_lessons', set.toList());
  }

  int completedLessonsInCategory(String category) {
    return completedLessons.where((k) => k.startsWith('$category|')).length;
  }

  // ━━━ Word Mastery (spaced repetition data) ━━━
  Map<String, int> get wordScores {
    final data = _prefs.getString('word_scores');
    if (data == null) return {};
    return (jsonDecode(data) as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, v as int));
  }

  Future<void> recordWordResult(String word, bool correct) async {
    final scores = wordScores;
    final current = scores[word] ?? 0;
    scores[word] =
        correct ? (current + 1).clamp(0, 5) : (current - 1).clamp(0, 5);
    await _prefs.setString('word_scores', jsonEncode(scores));
  }

  int getWordScore(String word) => wordScores[word] ?? 0;

  List<String> get weakWords {
    final scores = wordScores;
    return scores.entries
        .where((e) => e.value < 3)
        .map((e) => e.key)
        .toList();
  }

  List<String> get strongWords {
    final scores = wordScores;
    return scores.entries
        .where((e) => e.value >= 4)
        .map((e) => e.key)
        .toList();
  }

  // ━━━ Stats ━━━
  int get totalLessonsCompleted => completedLessons.length;
  int get totalWordsLearned =>
      wordScores.entries.where((e) => e.value >= 3).length;

  // ━━━ Coins ━━━
  int get coins => _prefs.getInt('coins') ?? 0;

  Future<void> addCoins(int amount) async {
    await _prefs.setInt('coins', coins + amount);
  }

  // ━━━ Daily Goal ━━━
  int get dailyGoal => _prefs.getInt('daily_goal') ?? 10;

  Future<void> setDailyGoal(int goal) async {
    await _prefs.setInt('daily_goal', goal);
  }

  // ━━━ Today Words Learned ━━━
  String get _todayKey =>
      'today_words_${DateTime.now().toIso8601String().substring(0, 10)}';

  int get todayWordsLearned => _prefs.getInt(_todayKey) ?? 0;

  Future<void> incrementTodayWords() async {
    await _prefs.setInt(_todayKey, todayWordsLearned + 1);
  }

  // ━━━ Favorite Words ━━━
  Set<String> get favoriteWords {
    final list = _prefs.getStringList('favorite_words');
    return list?.toSet() ?? {};
  }

  bool isFavorite(String wordId) => favoriteWords.contains(wordId);

  Future<void> toggleFavorite(String wordId) async {
    final set = favoriteWords;
    if (set.contains(wordId)) {
      set.remove(wordId);
    } else {
      set.add(wordId);
    }
    await _prefs.setStringList('favorite_words', set.toList());
  }

  // ━━━ Achievements ━━━
  Set<String> get unlockedAchievements {
    final list = _prefs.getStringList('unlocked_achievements');
    return list?.toSet() ?? {};
  }

  Future<void> unlockAchievement(String id) async {
    final set = unlockedAchievements..add(id);
    await _prefs.setStringList('unlocked_achievements', set.toList());
  }

  // ━━━ Settings ━━━
  bool get isDarkMode => _prefs.getBool('dark_mode') ?? false;

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool('dark_mode', value);
  }

  double get fontSize => _prefs.getDouble('font_size') ?? 1.0;

  Future<void> setFontSize(double size) async {
    await _prefs.setDouble('font_size', size);
  }

  bool get soundEnabled => _prefs.getBool('sound_enabled') ?? true;

  Future<void> setSoundEnabled(bool value) async {
    await _prefs.setBool('sound_enabled', value);
  }

  // ━━━ User Name ━━━
  String get userName => _prefs.getString('user_name') ?? '';

  Future<void> setUserName(String name) async {
    await _prefs.setString('user_name', name);
  }

  // ━━━ Review Queue ━━━
  List<String> get reviewQueue {
    return _prefs.getStringList('review_queue') ?? [];
  }

  Future<void> addToReviewQueue(String wordId) async {
    final queue = reviewQueue;
    if (!queue.contains(wordId)) {
      queue.add(wordId);
      await _prefs.setStringList('review_queue', queue);
    }
  }

  Future<void> removeFromReviewQueue(String wordId) async {
    final queue = reviewQueue..remove(wordId);
    await _prefs.setStringList('review_queue', queue);
  }

  // ━━━ Study Dates (for heatmap) ━━━
  Set<String> get studyDates {
    final list = _prefs.getStringList('study_dates');
    return list?.toSet() ?? {};
  }

  // ━━━ Reset ━━━
  Future<void> resetProgress() async {
    await _prefs.clear();
  }
}

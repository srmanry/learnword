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
  }

  // ━━━ Lesson Progress ━━━
  // Each category is split into lessons of ~6 words
  // Track which lessons are completed per category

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
  // Stores per-word correctness to bring weak words back in review

  Map<String, int> get wordScores {
    final data = _prefs.getString('word_scores');
    if (data == null) return {};
    return (jsonDecode(data) as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, v as int));
  }

  Future<void> recordWordResult(String word, bool correct) async {
    final scores = wordScores;
    final current = scores[word] ?? 0;
    scores[word] = correct ? (current + 1).clamp(0, 5) : (current - 1).clamp(0, 5);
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

  // ━━━ Stats ━━━
  int get totalLessonsCompleted => completedLessons.length;
  int get totalWordsLearned =>
      wordScores.entries.where((e) => e.value >= 3).length;
}

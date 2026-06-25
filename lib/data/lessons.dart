import 'words.dart';

class Lesson {
  final String key;
  final String category;
  final int number;
  final List<WordEntry> words;

  Lesson({
    required this.key,
    required this.category,
    required this.number,
    required this.words,
  });
}

const int wordsPerLesson = 6;

List<Lesson> getLessonsForCategory(String category) {
  final words = wordsByCategory(category);
  final lessons = <Lesson>[];
  for (int i = 0; i < words.length; i += wordsPerLesson) {
    final end = (i + wordsPerLesson).clamp(0, words.length);
    final chunk = words.sublist(i, end);
    final num = (i ~/ wordsPerLesson) + 1;
    lessons.add(Lesson(
      key: '$category|$num',
      category: category,
      number: num,
      words: chunk,
    ));
  }
  return lessons;
}

List<Lesson> getAllLessons() {
  final lessons = <Lesson>[];
  for (final cat in allCategories) {
    lessons.addAll(getLessonsForCategory(cat));
  }
  return lessons;
}

int totalLessonsInCategory(String category) =>
    getLessonsForCategory(category).length;

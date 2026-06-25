import 'package:flutter_test/flutter_test.dart';
import 'package:wordlearngame/data/words.dart';
import 'package:wordlearngame/data/lessons.dart';

void main() {
  test('All words have required fields', () {
    for (final word in allWords) {
      expect(word.english.isNotEmpty, true);
      expect(word.bangla.isNotEmpty, true);
      expect(word.pronunciation.isNotEmpty, true);
      expect(word.category.isNotEmpty, true);
    }
  });

  test('Word count is substantial', () {
    expect(allWords.length, greaterThan(300));
  });

  test('Categories are populated', () {
    for (final cat in allCategories) {
      expect(wordsByCategory(cat).isNotEmpty, true);
    }
  });

  test('Lessons are generated for all categories', () {
    final lessons = getAllLessons();
    expect(lessons.isNotEmpty, true);
    for (final cat in allCategories) {
      final catLessons = getLessonsForCategory(cat);
      expect(catLessons.isNotEmpty, true);
      for (final lesson in catLessons) {
        expect(lesson.words.isNotEmpty, true);
        expect(lesson.words.length, lessThanOrEqualTo(wordsPerLesson));
      }
    }
  });

  test('All words covered by lessons', () {
    final lessons = getAllLessons();
    final lessonWords = lessons.expand((l) => l.words).toSet();
    for (final word in allWords) {
      expect(lessonWords.contains(word), true,
          reason: '${word.english} not in any lesson');
    }
  });
}

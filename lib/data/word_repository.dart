import 'models/word.dart';
import 'seeds/words_seed.dart';
import 'seeds/ielts_words_seed.dart';
import 'seeds/gre_words_seed.dart';
import 'seeds/categories_seed.dart';
import 'models/category.dart';

List<Word> getAllWords() =>
    [...allSeedWords, ...ieltsSeedWords, ...greSeedWords];

List<Word> getWordsByCategory(String categoryId) =>
    getAllWords().where((w) => w.categoryId == categoryId).toList();

int getLessonCountForCategory(String categoryId) {
  final words = getWordsByCategory(categoryId);
  return (words.length / 10).ceil().clamp(1, 100);
}

List<Word> getWordsForLesson(String categoryId, int lessonNumber) =>
    getWordsByCategory(categoryId)
        .where((w) => w.lessonNumber == lessonNumber)
        .toList();

VocabCategory? getCategoryById(String id) {
  try {
    return allVocabCategories.firstWhere((c) => c.id == id);
  } catch (_) {
    return null;
  }
}

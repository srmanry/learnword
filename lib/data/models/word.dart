class Word {
  final String id;
  final String english;
  final String bangla;
  final String pronunciation;
  final String partOfSpeech;
  final String definition;
  final String exampleEn;
  final String exampleBn;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> relatedWords;
  final String categoryId;
  final int lessonNumber;

  const Word({
    required this.id,
    required this.english,
    required this.bangla,
    required this.pronunciation,
    this.partOfSpeech = '',
    this.definition = '',
    this.exampleEn = '',
    this.exampleBn = '',
    this.synonyms = const [],
    this.antonyms = const [],
    this.relatedWords = const [],
    required this.categoryId,
    this.lessonNumber = 1,
  });
}

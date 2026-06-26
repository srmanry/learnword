import 'package:flutter/material.dart';
import '../../data/models/category.dart';
import '../../data/models/word.dart';
import '../../data/word_repository.dart';
import '../../services/progress_service.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/word_card.dart';
import '../../core/constants/app_constants.dart';

class CategoryDetailScreen extends StatelessWidget {
  final VocabCategory category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService();
    final totalLessons = getLessonCountForCategory(category.id);
    final totalWords = getWordsByCategory(category.id).length;
    final categoryWords = getWordsByCategory(category.id);
    final learnedWords = progress.wordScores.entries
        .where((e) =>
            e.value >= AppConstants.masteryLevelRemembered &&
            categoryWords.any((w) => w.english == e.key))
        .length;
    final masteryPercent =
        totalWords > 0 ? ((learnedWords / totalWords) * 100).round() : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('${category.emoji} ${category.nameBn}'),
      ),
      body: Column(
        children: [
          // Header stats section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  category.color,
                  category.color.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  label: 'মোট শব্দ',
                  value: '$totalWords',
                  icon: Icons.library_books,
                ),
                _StatItem(
                  label: 'শেখা হয়েছে',
                  value: '$learnedWords',
                  icon: Icons.check_circle,
                ),
                _StatItem(
                  label: 'আয়ত্ত',
                  value: '$masteryPercent%',
                  icon: Icons.emoji_events,
                ),
              ],
            ),
          ),

          // Lesson path
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              itemCount: totalLessons,
              itemBuilder: (context, index) {
                final lessonNum = index + 1;
                final lessonKey = '${category.id}|$lessonNum';
                final isCompleted = progress.isLessonCompleted(lessonKey);
                final previousCompleted = index == 0 ||
                    progress.isLessonCompleted('${category.id}|$index');
                final isNext = !isCompleted && previousCompleted;
                final isLocked = !isCompleted && !isNext;
                final wordsInLesson =
                    getWordsForLesson(category.id, lessonNum);

                return _LessonNode(
                  lessonNum: lessonNum,
                  wordCount: wordsInLesson.length,
                  isCompleted: isCompleted,
                  isNext: isNext,
                  isLocked: isLocked,
                  isLast: index == totalLessons - 1,
                  categoryColor: category.color,
                  onTap: isLocked
                      ? null
                      : () => _showLessonBottomSheet(
                            context,
                            lessonNum,
                            wordsInLesson,
                          ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showLessonBottomSheet(
    BuildContext context,
    int lessonNum,
    List<Word> words,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.85,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    'লেসন $lessonNum',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${words.length} টি শব্দ',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: words.length,
                      itemBuilder: (_, i) => WordCard(word: words[i]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: category.color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Start Lesson',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _LessonNode extends StatelessWidget {
  final int lessonNum;
  final int wordCount;
  final bool isCompleted;
  final bool isNext;
  final bool isLocked;
  final bool isLast;
  final Color categoryColor;
  final VoidCallback? onTap;

  const _LessonNode({
    required this.lessonNum,
    required this.wordCount,
    required this.isCompleted,
    required this.isNext,
    required this.isLocked,
    required this.isLast,
    required this.categoryColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color circleColor;
    final IconData circleIcon;

    if (isCompleted) {
      circleColor = AppColors.success;
      circleIcon = Icons.check;
    } else if (isNext) {
      circleColor = AppColors.primary;
      circleIcon = Icons.play_arrow;
    } else {
      circleColor = Colors.grey[400]!;
      circleIcon = Icons.lock;
    }

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 90,
        child: Row(
          children: [
            // Vertical line + circle column
            SizedBox(
              width: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Vertical connector line
                  if (!isLast)
                    Positioned(
                      top: 45,
                      bottom: 0,
                      child: Container(
                        width: 3,
                        color: isCompleted
                            ? AppColors.success.withValues(alpha: 0.4)
                            : Colors.grey[300],
                      ),
                    ),
                  if (lessonNum > 1)
                    Positioned(
                      top: 0,
                      bottom: 45,
                      child: Container(
                        width: 3,
                        color: isCompleted || isNext
                            ? (isCompleted
                                ? AppColors.success.withValues(alpha: 0.4)
                                : AppColors.primary.withValues(alpha: 0.4))
                            : Colors.grey[300],
                      ),
                    ),
                  // Circle node
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: circleColor,
                      boxShadow: isNext
                          ? [
                              BoxShadow(
                                color: circleColor.withValues(alpha: 0.4),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      circleIcon,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Lesson info
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'লেসন $lessonNum',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isLocked ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$wordCount টি শব্দ',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

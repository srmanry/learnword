import 'package:flutter/material.dart';
import '../../services/progress_service.dart';
import '../../data/word_repository.dart';
import '../../data/models/word.dart';
import '../../widgets/word_card.dart';
import '../games/flashcard_game.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _progress = ProgressService();

  List<Word> _resolveWords(List<String> wordIds) {
    final allWords = getAllWords();
    final wordMap = {for (var w in allWords) w.id: w};
    return wordIds
        .where((id) => wordMap.containsKey(id))
        .map((id) => wordMap[id]!)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final weakWordIds = _progress.weakWords;
    final favoriteIds = _progress.favoriteWords.toList();
    final reviewQueueIds = _progress.reviewQueue;

    final weakWords = _resolveWords(weakWordIds);
    final favoriteWords = _resolveWords(favoriteIds);
    final reviewWords = _resolveWords(reviewQueueIds);

    final hasAnyWords =
        weakWords.isNotEmpty || favoriteWords.isNotEmpty || reviewWords.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('রিভিউ'),
      ),
      body: !hasAnyWords
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.school_outlined, size: 80, color: cs.outline),
                  const SizedBox(height: 16),
                  Text(
                    'এখনো কোনো রিভিউ শব্দ নেই',
                    style: TextStyle(fontSize: 18, color: cs.outline),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'লেসন শেষ করলে এখানে শব্দ দেখা যাবে',
                    style: TextStyle(color: cs.outline),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionCard(
                  context,
                  icon: Icons.trending_down,
                  iconColor: Colors.red,
                  title: 'দুর্বল শব্দ',
                  count: weakWords.length,
                  onTap: weakWords.isEmpty
                      ? null
                      : () => _startFlashcard(context, weakWords),
                ),
                const SizedBox(height: 12),
                _buildSectionCard(
                  context,
                  icon: Icons.favorite,
                  iconColor: Colors.pink,
                  title: 'পছন্দের শব্দ',
                  count: favoriteWords.length,
                  onTap: favoriteWords.isEmpty
                      ? null
                      : () => _startFlashcard(context, favoriteWords),
                ),
                const SizedBox(height: 12),
                _buildSectionCard(
                  context,
                  icon: Icons.queue,
                  iconColor: Colors.orange,
                  title: 'রিভিউ কিউ',
                  count: reviewWords.length,
                  onTap: reviewWords.isEmpty
                      ? null
                      : () => _startFlashcard(context, reviewWords),
                ),
                if (reviewWords.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'রিভিউ শব্দসমূহ',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ...reviewWords.map((w) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: WordCard(word: w),
                      )),
                ],
              ],
            ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required int count,
    VoidCallback? onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: Icon(icon, color: iconColor, size: 32),
        title: Text(title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios, size: 16, color: cs.outline),
          ],
        ),
        onTap: onTap,
      ),
    );
  }

  void _startFlashcard(BuildContext context, List<Word> words) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FlashcardGame(words: words),
      ),
    );
  }
}

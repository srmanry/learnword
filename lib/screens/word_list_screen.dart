import 'package:flutter/material.dart';
import '../data/words.dart';
import '../services/progress_service.dart';

class WordListScreen extends StatefulWidget {
  const WordListScreen({super.key});

  @override
  State<WordListScreen> createState() => _WordListScreenState();
}

class _WordListScreenState extends State<WordListScreen> {
  final _progress = ProgressService();
  String _selectedCategory = 'সব';
  String _searchQuery = '';

  List<WordEntry> get _filteredWords {
    var words = _selectedCategory == 'সব'
        ? allWords
        : wordsByCategory(_selectedCategory);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      words = words
          .where((w) =>
              w.english.toLowerCase().contains(q) ||
              w.bangla.contains(q) ||
              w.pronunciation.contains(q))
          .toList();
    }
    return words;
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['সব', ...allCategories];
    final words = _filteredWords;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'শব্দ তালিকা',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('${allWords.length} টি শব্দ',
                        style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        hintText: 'ইংরেজি, বাংলা বা উচ্চারণ খুঁজুন...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: cs.surfaceContainerHighest,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 42,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final selected = cat == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: Text(cat, style: const TextStyle(fontSize: 12)),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                        visualDensity: VisualDensity.compact,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
          body: words.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off,
                          size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text('কোনো শব্দ পাওয়া যায়নি',
                          style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  itemCount: words.length,
                  itemBuilder: (context, index) {
                    final word = words[index];
                    final score = _progress.getWordScore(word.english);
                    final mastered = score >= 3;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showWordDetail(word),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: mastered
                                    ? Colors.green.withValues(alpha: 0.15)
                                    : cs.primaryContainer,
                                child: mastered
                                    ? const Icon(Icons.check,
                                        color: Colors.green, size: 20)
                                    : Text(
                                        word.english[0],
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: cs.onPrimaryContainer,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(word.english,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${word.bangla}  (${word.pronunciation})',
                                      style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              // Mastery dots
                              Row(
                                children: List.generate(5, (i) {
                                  return Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.only(left: 3),
                                    decoration: BoxDecoration(
                                      color: i < score
                                          ? Colors.green
                                          : Colors.grey[300],
                                      shape: BoxShape.circle,
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  void _showWordDetail(WordEntry word) {
    final score = _progress.getWordScore(word.english);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(word.english,
                style: const TextStyle(
                    fontSize: 36, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'উচ্চারণ: ${word.pronunciation}',
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(word.bangla,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(word.category,
                  style:
                      TextStyle(color: Colors.grey[600], fontSize: 13)),
            ),

            // Mastery level
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('দক্ষতা: ',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ...List.generate(5, (i) {
                  return Icon(
                    i < score ? Icons.star : Icons.star_border,
                    color: i < score ? Colors.amber : Colors.grey[300],
                    size: 20,
                  );
                }),
              ],
            ),

            if (word.example.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text('উদাহরণ',
                        style: TextStyle(
                            color: Colors.grey[600], fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      word.example,
                      style: const TextStyle(
                          fontSize: 17, fontStyle: FontStyle.italic),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

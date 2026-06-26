import 'package:flutter/material.dart';
import '../../data/word_repository.dart';
import '../../data/models/word.dart';
import '../../widgets/word_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  List<Word> _results = [];
  final _allWords = getAllWords();

  void _search(String query) {
    setState(() {
      _query = query;
      if (query.trim().isEmpty) {
        _results = [];
        return;
      }
      final q = query.toLowerCase();
      _results = _allWords.where((w) {
        return w.english.toLowerCase().contains(q) ||
            w.bangla.toLowerCase().contains(q) ||
            w.definition.toLowerCase().contains(q) ||
            w.synonyms.any((s) => s.toLowerCase().contains(q));
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'শব্দ খুঁজুন...',
            border: InputBorder.none,
          ),
          onChanged: _search,
        ),
      ),
      body: _query.trim().isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search, size: 64, color: cs.outline),
                  const SizedBox(height: 16),
                  Text(
                    'শব্দ, অর্থ বা সমার্থক শব্দ খুঁজুন',
                    style: TextStyle(color: cs.outline, fontSize: 16),
                  ),
                ],
              ),
            )
          : _results.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off, size: 64, color: cs.outline),
                      const SizedBox(height: 16),
                      Text(
                        'কোনো শব্দ পাওয়া যায়নি',
                        style: TextStyle(color: cs.outline, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: WordCard(word: _results[index]),
                    );
                  },
                ),
    );
  }
}

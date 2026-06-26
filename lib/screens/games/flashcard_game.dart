import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/word.dart';
import '../../data/word_repository.dart';
import '../../services/progress_service.dart';
import '../../core/theme/app_colors.dart';

class FlashcardGame extends StatefulWidget {
  final List<Word>? words;
  const FlashcardGame({super.key, this.words});

  @override
  State<FlashcardGame> createState() => _FlashcardGameState();
}

class _FlashcardGameState extends State<FlashcardGame>
    with SingleTickerProviderStateMixin {
  late List<Word> _words;
  int _currentIndex = 0;
  int _knownCount = 0;
  int _unknownCount = 0;
  bool _isFlipped = false;

  late AnimationController _flipController;

  final _progress = ProgressService();

  @override
  void initState() {
    super.initState();
    _words = widget.words ?? (List<Word>.from(getAllWords())..shuffle(Random()));
    if (_words.length > 20) _words = _words.sublist(0, 20);

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  void _onKnow() async {
    final word = _words[_currentIndex];
    await _progress.recordWordResult(word.id, true);
    await _progress.addXp(5);
    _knownCount++;
    _nextCard();
  }

  void _onDontKnow() async {
    final word = _words[_currentIndex];
    await _progress.recordWordResult(word.id, false);
    _unknownCount++;
    _nextCard();
  }

  void _nextCard() {
    if (_currentIndex + 1 >= _words.length) {
      _showCompletionDialog();
      return;
    }
    setState(() {
      _currentIndex++;
      _isFlipped = false;
    });
    _flipController.reset();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('অভিনন্দন!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.celebration, size: 64, color: AppColors.xpGold),
            const SizedBox(height: 16),
            Text('মোট কার্ড: ${_words.length}'),
            Text('জানি: $_knownCount',
                style: const TextStyle(color: Colors.green)),
            Text('জানি না: $_unknownCount',
                style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 8),
            Text('অর্জিত XP: ${_knownCount * 5}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('ফিরে যান'),
          ),
        ],
      ),
    );
  }

  Widget _buildFront(Word word) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              word.english,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            if (word.partOfSpeech.isNotEmpty)
              Chip(
                label: Text(word.partOfSpeech),
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                labelStyle: const TextStyle(color: Colors.white),
              ),
            const SizedBox(height: 20),
            Text(
              'ট্যাপ করে উল্টান',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack(Word word) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(pi),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.success,
              AppColors.success.withValues(alpha: 0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.success.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  word.bangla,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (word.pronunciation.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '/${word.pronunciation}/',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (word.definition.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    word.definition,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (word.exampleEn.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      word.exampleEn,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('ফ্ল্যাশকার্ড')),
        body: const Center(child: Text('কোনো শব্দ পাওয়া যায়নি')),
      );
    }

    final word = _words[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ফ্ল্যাশকার্ড'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Progress indicator
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_currentIndex + 1}/${_words.length}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  width: 200,
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / _words.length,
                    backgroundColor: Colors.grey.shade200,
                    color: AppColors.primary,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),

          // Card
          Expanded(
            child: GestureDetector(
              onTap: _flipCard,
              child: AnimatedBuilder(
                animation: _flipController,
                builder: (context, child) {
                  final angle = _flipController.value * pi;
                  final isFront = _flipController.value < 0.5;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: isFront ? _buildFront(word) : _buildBack(word),
                  );
                },
              ),
            ),
          ),

          // Buttons
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _onDontKnow,
                    icon: const Icon(Icons.close),
                    label: const Text('জানি না'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _onKnow,
                    icon: const Icon(Icons.check),
                    label: const Text('জানি'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade400,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

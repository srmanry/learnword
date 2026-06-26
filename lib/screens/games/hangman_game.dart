import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/word.dart';
import '../../data/word_repository.dart';
import '../../services/progress_service.dart';

class HangmanGame extends StatefulWidget {
  const HangmanGame({super.key});

  @override
  State<HangmanGame> createState() => _HangmanGameState();
}

class _HangmanGameState extends State<HangmanGame> {
  final _progress = ProgressService();
  late Word _word;
  final Set<String> _guessedLetters = {};
  int _wrongGuesses = 0;
  bool _gameOver = false;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _pickWord();
  }

  void _pickWord() {
    final allWords = getAllWords();
    final learnedIds = _progress.wordScores.keys.toSet();

    List<Word> candidates = allWords
        .where((w) => learnedIds.contains(w.id))
        .toList();
    if (candidates.isEmpty) candidates = allWords;

    candidates.shuffle(Random());
    _word = candidates.first;
  }

  String get _wordUpper => _word.english.toUpperCase();

  bool get _allRevealed =>
      _wordUpper.split('').every((ch) =>
          !RegExp(r'[A-Z]').hasMatch(ch) || _guessedLetters.contains(ch));

  void _guessLetter(String letter) {
    if (_gameOver || _guessedLetters.contains(letter)) return;

    setState(() {
      _guessedLetters.add(letter);
      if (!_wordUpper.contains(letter)) {
        _wrongGuesses++;
        if (_wrongGuesses >= 6) {
          _gameOver = true;
          _won = false;
        }
      } else if (_allRevealed) {
        _gameOver = true;
        _won = true;
        _progress.addXp(20);
      }
    });
  }

  void _newGame() {
    setState(() {
      _guessedLetters.clear();
      _wrongGuesses = 0;
      _gameOver = false;
      _won = false;
      _pickWord();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('হ্যাংম্যান'),
        backgroundColor: Colors.red.shade600,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Hint
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text('ইঙ্গিত (বাংলা অর্থ):',
                      style: TextStyle(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(
                    _word.bangla,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Hangman figure
            SizedBox(
              height: 180,
              child: CustomPaint(
                painter: _HangmanPainter(_wrongGuesses),
                size: const Size(160, 180),
              ),
            ),

            const SizedBox(height: 16),

            // Word display
            Wrap(
              spacing: 8,
              children: _wordUpper.split('').map((ch) {
                if (!RegExp(r'[A-Z]').hasMatch(ch)) {
                  return Text(ch, style: const TextStyle(fontSize: 28));
                }
                final revealed = _guessedLetters.contains(ch) || _gameOver;
                return Container(
                  width: 32,
                  padding: const EdgeInsets.only(bottom: 4),
                  decoration: const BoxDecoration(
                    border: Border(
                        bottom: BorderSide(color: Colors.black, width: 2)),
                  ),
                  child: Text(
                    revealed ? ch : ' ',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _gameOver && !_guessedLetters.contains(ch)
                          ? Colors.red
                          : Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 8),

            // Game over message
            if (_gameOver)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Icon(
                      _won ? Icons.celebration : Icons.sentiment_very_dissatisfied,
                      size: 48,
                      color: _won ? Colors.green : Colors.red,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _won ? 'অভিনন্দন! +20 XP' : 'হেরে গেছেন!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _won ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _newGame,
                      icon: const Icon(Icons.refresh),
                      label: const Text('নতুন গেম'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

            const Spacer(),

            // Letter keyboard
            if (!_gameOver)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: List.generate(26, (i) {
                  final letter = String.fromCharCode(65 + i);
                  final used = _guessedLetters.contains(letter);
                  final correct = _wordUpper.contains(letter);
                  return SizedBox(
                    width: 40,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: used ? null : () => _guessLetter(letter),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: used
                            ? (correct ? Colors.green.shade200 : Colors.red.shade200)
                            : Colors.blue.shade50,
                        foregroundColor: used ? Colors.grey : Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(letter,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  );
                }),
              ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _HangmanPainter extends CustomPainter {
  final int wrongGuesses;
  _HangmanPainter(this.wrongGuesses);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.brown.shade700
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final bodyPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Gallows
    // Base
    canvas.drawLine(
        Offset(20, size.height - 10), Offset(100, size.height - 10), paint);
    // Pole
    canvas.drawLine(const Offset(60, 10), Offset(60, size.height - 10), paint);
    // Top
    canvas.drawLine(const Offset(60, 10), const Offset(130, 10), paint);
    // Rope
    canvas.drawLine(const Offset(130, 10), const Offset(130, 35), paint);

    // Body parts
    if (wrongGuesses >= 1) {
      // Head
      canvas.drawCircle(const Offset(130, 50), 15, bodyPaint);
    }
    if (wrongGuesses >= 2) {
      // Body
      canvas.drawLine(const Offset(130, 65), const Offset(130, 110), bodyPaint);
    }
    if (wrongGuesses >= 3) {
      // Left arm
      canvas.drawLine(const Offset(130, 75), const Offset(105, 95), bodyPaint);
    }
    if (wrongGuesses >= 4) {
      // Right arm
      canvas.drawLine(const Offset(130, 75), const Offset(155, 95), bodyPaint);
    }
    if (wrongGuesses >= 5) {
      // Left leg
      canvas.drawLine(
          const Offset(130, 110), const Offset(110, 140), bodyPaint);
    }
    if (wrongGuesses >= 6) {
      // Right leg
      canvas.drawLine(
          const Offset(130, 110), const Offset(150, 140), bodyPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HangmanPainter oldDelegate) =>
      oldDelegate.wrongGuesses != wrongGuesses;
}

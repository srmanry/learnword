import 'dart:math';
import 'package:flutter/material.dart';
import '../data/words.dart';
import '../data/lessons.dart';
import '../services/progress_service.dart';

enum _RoundType { introduce, easyPick, hardPick, pronunciation, sentence }

class _Round {
  final _RoundType type;
  final WordEntry word;
  final List<WordEntry> options;
  final int correctIndex;

  _Round({
    required this.type,
    required this.word,
    this.options = const [],
    this.correctIndex = 0,
  });
}

class LessonScreen extends StatefulWidget {
  final Lesson lesson;
  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen>
    with TickerProviderStateMixin {
  final _progress = ProgressService();
  final _random = Random();

  late List<_Round> _rounds;
  int _currentRound = 0;
  int _xpEarned = 0;
  int _correctCount = 0;
  int _wrongCount = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _lessonComplete = false;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _successController;
  late Animation<double> _successAnimation;

  @override
  void initState() {
    super.initState();
    _progress.checkHeartRefill();
    _buildRounds();

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _successController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _successAnimation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _successController.dispose();
    super.dispose();
  }

  void _buildRounds() {
    _rounds = [];
    final words = widget.lesson.words;
    final allOther = allWords.where((w) => !words.contains(w)).toList();

    // Round 1: Introduce all words (swipe through)
    for (final w in words) {
      _rounds.add(_Round(type: _RoundType.introduce, word: w));
    }

    // Round 2: Easy pick - 2 options, English → Bangla
    for (final w in words.toList()..shuffle(_random)) {
      final wrong = (allOther.toList()..shuffle(_random)).first;
      final opts = [w, wrong]..shuffle(_random);
      _rounds.add(_Round(
        type: _RoundType.easyPick,
        word: w,
        options: opts,
        correctIndex: opts.indexOf(w),
      ));
    }

    // Round 3: Hard pick - 4 options, mixed direction
    for (final w in words.toList()..shuffle(_random)) {
      final wrongs = (allOther.toList()..shuffle(_random)).take(3).toList();
      final opts = [w, ...wrongs]..shuffle(_random);
      _rounds.add(_Round(
        type: _RoundType.hardPick,
        word: w,
        options: opts,
        correctIndex: opts.indexOf(w),
      ));
    }

    // Round 4: Pronunciation - show pronunciation, pick the word
    for (final w in words.toList()..shuffle(_random)) {
      final wrongs = (allOther.toList()..shuffle(_random)).take(3).toList();
      final opts = [w, ...wrongs]..shuffle(_random);
      _rounds.add(_Round(
        type: _RoundType.pronunciation,
        word: w,
        options: opts,
        correctIndex: opts.indexOf(w),
      ));
    }

    // Round 5: Sentence - fill in blank
    final wordsWithExamples = words.where((w) => w.example.isNotEmpty).toList();
    for (final w in wordsWithExamples.toList()..shuffle(_random)) {
      final wrongs = (allOther.where((o) => o.example.isNotEmpty).toList()
            ..shuffle(_random))
          .take(3)
          .toList();
      if (wrongs.length < 3) continue;
      final opts = [w, ...wrongs]..shuffle(_random);
      _rounds.add(_Round(
        type: _RoundType.sentence,
        word: w,
        options: opts,
        correctIndex: opts.indexOf(w),
      ));
    }

    _currentRound = 0;
    _xpEarned = 0;
    _correctCount = 0;
    _wrongCount = 0;
  }

  void _selectOption(int index) {
    if (_answered) return;
    final round = _rounds[_currentRound];
    final correct = index == round.correctIndex;

    setState(() {
      _selectedOption = index;
      _answered = true;
    });

    _progress.recordWordResult(round.word.english, correct);

    if (correct) {
      _xpEarned += 10;
      _correctCount++;
      _successController.forward(from: 0);
    } else {
      _wrongCount++;
      _progress.loseHeart();
      _shakeController.forward(from: 0);
    }
  }

  void _nextRound() {
    if (_progress.hearts <= 0) {
      _showNoHeartsDialog();
      return;
    }

    if (_currentRound + 1 >= _rounds.length) {
      _completeLesson();
      return;
    }

    setState(() {
      _currentRound++;
      _selectedOption = null;
      _answered = false;
    });
  }

  void _skipIntro() {
    // Skip to the next non-introduce round or the next card
    _nextRound();
  }

  void _completeLesson() {
    _progress.completeLesson(widget.lesson.key);
    _progress.addXp(_xpEarned);
    setState(() => _lessonComplete = true);
  }

  void _showNoHeartsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.heart_broken, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'প্রাণ শেষ!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '৩০ মিনিট পর প্রাণ রিফিল হবে।\nআপাতত আগের শব্দগুলো রিভিউ করুন।',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('হোমে যান'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_lessonComplete) return _buildCompleteScreen();

    final round = _rounds[_currentRound];
    final totalRounds = _rounds.length;
    final hearts = _progress.hearts;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: close, progress, hearts
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _confirmExit,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_currentRound + 1) / totalRounds,
                        minHeight: 10,
                        backgroundColor: Colors.grey[200],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Hearts
                  Row(
                    children: [
                      Icon(
                        Icons.favorite,
                        color: hearts > 0 ? Colors.red : Colors.grey,
                        size: 22,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$hearts',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: hearts > 0 ? Colors.red : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Main content
            Expanded(
              child: switch (round.type) {
                _RoundType.introduce => _buildIntroduceRound(round),
                _RoundType.easyPick => _buildEasyPickRound(round),
                _RoundType.hardPick => _buildHardPickRound(round),
                _RoundType.pronunciation => _buildPronunciationRound(round),
                _RoundType.sentence => _buildSentenceRound(round),
              },
            ),
          ],
        ),
      ),
    );
  }

  // ━━━ ROUND: Introduce ━━━
  Widget _buildIntroduceRound(_Round round) {
    final word = round.word;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'নতুন শব্দ',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const Spacer(),
          Text(
            word.english,
            style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              word.pronunciation,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            word.bangla,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          if (word.example.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text('উদাহরণ',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    word.example,
                    style: const TextStyle(
                        fontSize: 18, fontStyle: FontStyle.italic),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: _skipIntro,
              child: const Text('বুঝেছি, পরের শব্দ',
                  style: TextStyle(fontSize: 17)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ━━━ ROUND: Easy Pick (2 options) ━━━
  Widget _buildEasyPickRound(_Round round) {
    return _buildQuizRound(
      badge: 'সহজ',
      badgeColor: Colors.green,
      question: 'এই শব্দের বাংলা অর্থ কী?',
      displayWord: round.word.english,
      subText: 'উচ্চারণ: ${round.word.pronunciation}',
      round: round,
      optionText: (w) => w.bangla,
    );
  }

  // ━━━ ROUND: Hard Pick (4 options, Bangla → English) ━━━
  Widget _buildHardPickRound(_Round round) {
    return _buildQuizRound(
      badge: 'চ্যালেঞ্জ',
      badgeColor: Colors.orange,
      question: 'এই বাংলা শব্দের ইংরেজি কী?',
      displayWord: round.word.bangla,
      subText: null,
      round: round,
      optionText: (w) => w.english,
    );
  }

  // ━━━ ROUND: Pronunciation ━━━
  Widget _buildPronunciationRound(_Round round) {
    return _buildQuizRound(
      badge: 'উচ্চারণ',
      badgeColor: Colors.purple,
      question: 'এই উচ্চারণের শব্দ কোনটি?',
      displayWord: round.word.pronunciation,
      subText: null,
      round: round,
      optionText: (w) => '${w.english} — ${w.bangla}',
    );
  }

  // ━━━ ROUND: Sentence ━━━
  Widget _buildSentenceRound(_Round round) {
    final blanked =
        round.word.example.replaceAll(RegExp(round.word.english, caseSensitive: false), '______');
    return _buildQuizRound(
      badge: 'বাক্য',
      badgeColor: Colors.teal,
      question: 'শূন্যস্থান পূরণ করুন:',
      displayWord: blanked,
      displayWordSize: 22,
      subText: null,
      round: round,
      optionText: (w) => w.english,
    );
  }

  // ━━━ Shared quiz builder ━━━
  Widget _buildQuizRound({
    required String badge,
    required Color badgeColor,
    required String question,
    required String displayWord,
    double displayWordSize = 36,
    String? subText,
    required _Round round,
    required String Function(WordEntry) optionText,
  }) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badge,
              style: TextStyle(
                color: badgeColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            question,
            style: TextStyle(color: Colors.grey[600], fontSize: 15),
          ),
          const SizedBox(height: 16),

          // Display word
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  displayWord,
                  style: TextStyle(
                    fontSize: displayWordSize,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (subText != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    subText,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 15,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const Spacer(),

          // Options
          ...List.generate(round.options.length, (index) {
            final isCorrect = index == round.correctIndex;
            final isSelected = index == _selectedOption;
            Color? bg;
            Color? border;
            if (_answered) {
              if (isCorrect) {
                bg = Colors.green.withValues(alpha: 0.1);
                border = Colors.green;
              } else if (isSelected) {
                bg = Colors.red.withValues(alpha: 0.1);
                border = Colors.red;
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnimatedBuilder(
                animation: _answered && isSelected && !isCorrect
                    ? _shakeAnimation
                    : const AlwaysStoppedAnimation(0),
                builder: (context, child) {
                  final dx = _answered && isSelected && !isCorrect
                      ? sin(_shakeAnimation.value * 3 * pi) * 8
                      : 0.0;
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                },
                child: SizedBox(
                  width: double.infinity,
                  child: Material(
                    color: bg ?? Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: border ??
                            Theme.of(context).colorScheme.outlineVariant,
                        width: border != null ? 2 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: () => _selectOption(index),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                optionText(round.options[index]),
                                style: const TextStyle(fontSize: 17),
                              ),
                            ),
                            if (_answered && isCorrect)
                              const Icon(Icons.check_circle,
                                  color: Colors.green, size: 24),
                            if (_answered && isSelected && !isCorrect)
                              const Icon(Icons.cancel,
                                  color: Colors.red, size: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),

          // Feedback & continue
          if (_answered) ...[
            AnimatedBuilder(
              animation: _selectedOption == round.correctIndex
                  ? _successAnimation
                  : const AlwaysStoppedAnimation(0),
              builder: (context, child) {
                final scale = _selectedOption == round.correctIndex
                    ? _successAnimation.value
                    : 1.0;
                return Transform.scale(scale: 0.8 + 0.2 * scale, child: child);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _selectedOption == round.correctIndex
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _selectedOption == round.correctIndex
                          ? Icons.check_circle
                          : Icons.info_outline,
                      color: _selectedOption == round.correctIndex
                          ? Colors.green
                          : Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _selectedOption == round.correctIndex
                            ? 'চমৎকার! +10 XP'
                            : 'সঠিক উত্তর: ${optionText(round.options[round.correctIndex])}',
                        style: TextStyle(
                          color: _selectedOption == round.correctIndex
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _nextRound,
                child: const Text('চালিয়ে যান',
                    style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ━━━ Lesson Complete Screen ━━━
  Widget _buildCompleteScreen() {
    final accuracy =
        _correctCount + _wrongCount > 0
            ? (_correctCount / (_correctCount + _wrongCount) * 100).round()
            : 0;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events,
                    size: 56, color: Colors.amber),
              ),
              const SizedBox(height: 24),
              const Text(
                'লেসন সম্পন্ন!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '${widget.lesson.category} - লেসন ${widget.lesson.number}',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
              const SizedBox(height: 32),

              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CompleteStat(
                    icon: Icons.bolt,
                    color: Colors.amber,
                    value: '+$_xpEarned',
                    label: 'XP',
                  ),
                  _CompleteStat(
                    icon: Icons.check_circle,
                    color: Colors.green,
                    value: '$accuracy%',
                    label: 'সঠিক',
                  ),
                  _CompleteStat(
                    icon: Icons.local_fire_department,
                    color: Colors.orange,
                    value: '${_progress.streak}',
                    label: 'স্ট্রিক',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // XP bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'লেভেল ${_progress.level}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${_progress.xpToNextLevel} XP বাকি',
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _progress.levelProgress,
                        minHeight: 10,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('চালিয়ে যান',
                      style: TextStyle(fontSize: 17)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmExit() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('লেসন ছাড়বেন?'),
        content: const Text('এখনকার অগ্রগতি হারিয়ে যাবে।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('না'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('হ্যাঁ, বের হই'),
          ),
        ],
      ),
    );
  }
}

class _CompleteStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _CompleteStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label,
            style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }
}

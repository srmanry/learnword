import 'package:flutter/material.dart';
import '../data/words.dart';
import '../data/lessons.dart';
import '../services/progress_service.dart';
import 'lesson_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _progress = ProgressService();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final categories = allCategories;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await _progress.checkHeartRefill();
            setState(() {});
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getGreeting(),
                                  style: TextStyle(
                                      color: Colors.grey[600], fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'শব্দ শিখি',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          // Hearts
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.favorite,
                                    color: Colors.red, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  '${_progress.hearts}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Streak
                          if (_progress.streak > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.local_fire_department,
                                      color: Colors.orange, size: 18),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${_progress.streak}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // XP & Level card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              cs.primary,
                              cs.primary.withValues(alpha: 0.7)
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${_progress.level}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'লেভেল ${_progress.level}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: _progress.levelProgress,
                                      minHeight: 8,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.25),
                                      valueColor:
                                          const AlwaysStoppedAnimation(
                                              Colors.white),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_progress.xp} XP — আরও ${_progress.xpToNextLevel} XP',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Quick stats
                      Row(
                        children: [
                          _MiniStat(
                            icon: Icons.school,
                            value: '${_progress.totalLessonsCompleted}',
                            label: 'লেসন',
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 10),
                          _MiniStat(
                            icon: Icons.auto_awesome,
                            value: '${_progress.totalWordsLearned}',
                            label: 'শব্দ শিখেছেন',
                            color: Colors.green,
                          ),
                          const SizedBox(width: 10),
                          _MiniStat(
                            icon: Icons.category,
                            value: '${allWords.length}',
                            label: 'মোট শব্দ',
                            color: Colors.purple,
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),

              // Category sections with lessons
              ...categories.expand((cat) => [
                    SliverToBoxAdapter(
                      child: _CategoryHeader(
                        category: cat,
                        progress: _progress,
                        icon: _categoryIcon(cat),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _LessonRow(
                        category: cat,
                        progress: _progress,
                        onLessonTap: (lesson) => _startLesson(lesson),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  ]),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  void _startLesson(Lesson lesson) {
    if (_progress.hearts <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('প্রাণ শেষ! কিছুক্ষণ অপেক্ষা করুন।'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)),
    ).then((_) => setState(() {}));
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'সুপ্রভাত!';
    if (hour < 17) return 'শুভ বিকেল!';
    if (hour < 20) return 'শুভ সন্ধ্যা!';
    return 'শুভ রাত্রি!';
  }

  IconData _categoryIcon(String cat) {
    return switch (cat) {
      'সর্বনাম' => Icons.person,
      'সাহায্যকারী ক্রিয়া' => Icons.handshake,
      'কাজের শব্দ' => Icons.directions_run,
      'প্রশ্নবোধক' => Icons.help_outline,
      'সময় ও স্থান' => Icons.access_time,
      'অব্যয়' => Icons.link,
      'বিশেষণ' => Icons.star_outline,
      'মানুষ ও সম্পর্ক' => Icons.people,
      'জিনিস ও স্থান' => Icons.place,
      'পরিমাণ ও অন্যান্য' => Icons.tag,
      'শরীর' => Icons.accessibility_new,
      'প্রকৃতি ও আবহাওয়া' => Icons.wb_sunny,
      'রং' => Icons.palette,
      'সংখ্যা' => Icons.numbers,
      'খাবার ও পানীয়' => Icons.restaurant,
      'আবেগ ও অনুভূতি' => Icons.favorite_border,
      _ => Icons.label,
    };
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(value,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            Text(label,
                style: TextStyle(color: Colors.grey[600], fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  final String category;
  final ProgressService progress;
  final IconData icon;

  const _CategoryHeader({
    required this.category,
    required this.progress,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final totalLessons = totalLessonsInCategory(category);
    final completed = progress.completedLessonsInCategory(category);
    final allDone = completed >= totalLessons;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              category,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ),
          if (allDone)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 14),
                  SizedBox(width: 4),
                  Text('সম্পন্ন',
                      style: TextStyle(
                          color: Colors.green,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            )
          else
            Text(
              '$completed/$totalLessons',
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  final String category;
  final ProgressService progress;
  final void Function(Lesson) onLessonTap;

  const _LessonRow({
    required this.category,
    required this.progress,
    required this.onLessonTap,
  });

  @override
  Widget build(BuildContext context) {
    final lessons = getLessonsForCategory(category);
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: lessons.length,
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          final completed = progress.isLessonCompleted(lesson.key);

          // A lesson is "next" if it's not completed and the previous one is
          final isNext = !completed &&
              (index == 0 ||
                  progress.isLessonCompleted(lessons[index - 1].key));
          final isLocked = !completed && !isNext;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: isLocked ? null : () => onLessonTap(lesson),
              child: SizedBox(
                width: 72,
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: completed
                            ? Colors.green
                            : isNext
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[300],
                        shape: BoxShape.circle,
                        boxShadow: isNext
                            ? [
                                BoxShadow(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                        border: isNext
                            ? Border.all(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.5),
                                width: 3,
                              )
                            : null,
                      ),
                      child: Center(
                        child: completed
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 26)
                            : isLocked
                                ? Icon(Icons.lock,
                                    color: Colors.grey[500], size: 22)
                                : Icon(Icons.play_arrow,
                                    color: Colors.white, size: 26),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${lesson.number}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isLocked ? Colors.grey[400] : null,
                      ),
                    ),
                    Text(
                      '${lesson.words.length} শব্দ',
                      style: TextStyle(
                          fontSize: 10, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

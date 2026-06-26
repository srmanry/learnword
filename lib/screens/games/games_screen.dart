import 'package:flutter/material.dart';
import '../../services/progress_service.dart';
import '../../core/theme/app_colors.dart';
import 'flashcard_game.dart';
import 'hangman_game.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService();
    final learned = progress.totalWordsLearned;

    final games = [
      _GameItem(
        icon: Icons.style,
        name: 'ফ্ল্যাশকার্ড',
        description: 'কার্ড উল্টিয়ে শব্দ শিখুন',
        colors: [Colors.blue.shade600, Colors.blue.shade400],
        requiresWords: 0,
        onTap: (ctx) => Navigator.push(
          ctx,
          MaterialPageRoute(builder: (_) => const FlashcardGame()),
        ),
      ),
      _GameItem(
        icon: Icons.gesture,
        name: 'হ্যাংম্যান',
        description: 'অক্ষর অনুমান করে শব্দ খুঁজুন',
        colors: [Colors.red.shade600, Colors.red.shade400],
        requiresWords: 0,
        onTap: (ctx) => Navigator.push(
          ctx,
          MaterialPageRoute(builder: (_) => const HangmanGame()),
        ),
      ),
      _GameItem(
        icon: Icons.quiz,
        name: 'শব্দ কুইজ',
        description: 'সঠিক অর্থ বেছে নিন',
        colors: [Colors.green.shade600, Colors.green.shade400],
        requiresWords: 20,
        onTap: (ctx) => ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(content: Text('Coming Soon!')),
        ),
      ),
      _GameItem(
        icon: Icons.speed,
        name: 'স্পিড চ্যালেঞ্জ',
        description: 'সময়ের সাথে পাল্লা দিন',
        colors: [Colors.orange.shade600, Colors.orange.shade400],
        requiresWords: 20,
        onTap: (ctx) => ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(content: Text('Coming Soon!')),
        ),
      ),
      _GameItem(
        icon: Icons.grid_view,
        name: 'মেমোরি ম্যাচ',
        description: 'জোড়া মিলান',
        colors: [Colors.purple.shade600, Colors.purple.shade400],
        requiresWords: 20,
        onTap: (ctx) => ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(content: Text('Coming Soon!')),
        ),
      ),
      _GameItem(
        icon: Icons.today,
        name: 'দৈনিক চ্যালেঞ্জ',
        description: 'প্রতিদিনের বিশেষ চ্যালেঞ্জ',
        colors: [Colors.teal.shade600, Colors.teal.shade400],
        requiresWords: 20,
        onTap: (ctx) => ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(content: Text('Coming Soon!')),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('গেম', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: games.length,
          itemBuilder: (context, index) {
            final game = games[index];
            final locked = learned < game.requiresWords && game.requiresWords > 0;
            return GestureDetector(
              onTap: locked ? null : () => game.onTap(context),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: locked
                        ? [Colors.grey.shade400, Colors.grey.shade300]
                        : game.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(game.icon, size: 48, color: Colors.white),
                          const SizedBox(height: 12),
                          Text(
                            game.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            game.description,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    if (locked)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lock, color: Colors.white, size: 36),
                              const SizedBox(height: 4),
                              Text(
                                '${game.requiresWords}+ শব্দ শিখুন',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GameItem {
  final IconData icon;
  final String name;
  final String description;
  final List<Color> colors;
  final int requiresWords;
  final void Function(BuildContext) onTap;

  const _GameItem({
    required this.icon,
    required this.name,
    required this.description,
    required this.colors,
    required this.requiresWords,
    required this.onTap,
  });
}

import 'package:flutter/material.dart';
import '../../services/progress_service.dart';
import '../../data/models/achievement.dart';
import '../../widgets/stat_card.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _progress = ProgressService();

  void _editName(BuildContext context) {
    final controller = TextEditingController(text: _progress.userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('নাম পরিবর্তন'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'আপনার নাম লিখুন'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          TextButton(
            onPressed: () {
              _progress.setUserName(controller.text.trim());
              Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('সেভ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scores = _progress.wordScores;
    final masteredCount =
        scores.entries.where((e) => e.value >= 5).length;
    final weakWordIds = _progress.weakWords;
    final strongWordIds =
        scores.entries.where((e) => e.value >= 4).map((e) => e.key).toList();
    final studyDates = _progress.studyDates;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ━━━ Avatar Section ━━━
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: cs.primaryContainer,
                        child: Icon(Icons.person, size: 50, color: cs.primary),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: cs.surface, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              '${_progress.level}',
                              style: TextStyle(
                                color: cs.onPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _editName(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _progress.userName.isEmpty
                              ? 'শিক্ষার্থী'
                              : _progress.userName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.edit, size: 16, color: cs.outline),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ━━━ Stats Grid ━━━
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.1,
              children: [
                StatCard(
                  label: 'শেখা শব্দ',
                  value: '${_progress.totalWordsLearned}',
                  icon: Icons.book,
                  iconColor: Colors.blue,
                ),
                StatCard(
                  label: 'মাস্টার্ড',
                  value: '$masteredCount',
                  icon: Icons.star,
                  iconColor: Colors.amber,
                ),
                StatCard(
                  label: 'XP',
                  value: '${_progress.xp}',
                  icon: Icons.bolt,
                  iconColor: Colors.orange,
                ),
                StatCard(
                  label: 'লেভেল',
                  value: '${_progress.level}',
                  icon: Icons.trending_up,
                  iconColor: Colors.green,
                ),
                StatCard(
                  label: 'স্ট্রিক',
                  value: '${_progress.streak}',
                  icon: Icons.local_fire_department,
                  iconColor: Colors.red,
                ),
                StatCard(
                  label: 'কয়েন',
                  value: '${_progress.coins}',
                  icon: Icons.monetization_on,
                  iconColor: Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ━━━ Achievements ━━━
            Text('অর্জন', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allAchievements.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final achievement = allAchievements[index];
                  final unlocked =
                      _progress.unlockedAchievements.contains(achievement.id);
                  return Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: unlocked
                            ? cs.primaryContainer
                            : Colors.grey.shade300,
                        child: Icon(
                          achievement.icon,
                          color: unlocked ? cs.primary : Colors.grey,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 64,
                        child: Text(
                          achievement.titleBn,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: unlocked ? null : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // ━━━ Learning Calendar (last 30 days) ━━━
            Text('শেখার ক্যালেন্ডার',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 24,
              child: Row(
                children: List.generate(30, (i) {
                  final date = DateTime.now()
                      .subtract(Duration(days: 29 - i))
                      .toIso8601String()
                      .substring(0, 10);
                  final studied = studyDates.contains(date);
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: studied ? Colors.green : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),

            // ━━━ Weak Words ━━━
            if (weakWordIds.isNotEmpty) ...[
              Text('দুর্বল শব্দ',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: weakWordIds
                    .map((id) => Chip(label: Text(id)))
                    .toList(),
              ),
              const SizedBox(height: 24),
            ],

            // ━━━ Strong Words ━━━
            if (strongWordIds.isNotEmpty) ...[
              Text('শক্তিশালী শব্দ',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: strongWordIds
                    .map((id) => Chip(label: Text(id)))
                    .toList(),
              ),
              const SizedBox(height: 24),
            ],

            // ━━━ Settings Button ━━━
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.settings),
                label: const Text('সেটিংস'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

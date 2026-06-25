import 'package:flutter/material.dart';
import '../data/words.dart';
import '../data/lessons.dart';
import '../services/progress_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _progress = ProgressService();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final categories = allCategories;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 8),
              Text(
                'আমার অগ্রগতি',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Level circle
              Center(
                child: SizedBox(
                  width: 140,
                  height: 140,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 140,
                        height: 140,
                        child: CircularProgressIndicator(
                          value: _progress.levelProgress,
                          strokeWidth: 10,
                          backgroundColor: cs.surfaceContainerHighest,
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'লেভেল',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 12),
                          ),
                          Text(
                            '${_progress.level}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary,
                                ),
                          ),
                          Text(
                            '${_progress.xp} XP',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Stats
              Row(
                children: [
                  Expanded(
                      child: _StatCard(
                          icon: Icons.local_fire_department,
                          iconColor: Colors.orange,
                          value: '${_progress.streak}',
                          label: 'দিনের স্ট্রিক')),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _StatCard(
                          icon: Icons.school,
                          iconColor: Colors.blue,
                          value: '${_progress.totalLessonsCompleted}',
                          label: 'লেসন সম্পন্ন')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: _StatCard(
                          icon: Icons.auto_awesome,
                          iconColor: Colors.green,
                          value: '${_progress.totalWordsLearned}',
                          label: 'শব্দ শিখেছেন')),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _StatCard(
                          icon: Icons.favorite,
                          iconColor: Colors.red,
                          value: '${_progress.hearts}/5',
                          label: 'প্রাণ')),
                ],
              ),

              const SizedBox(height: 28),

              Text(
                'ক্যাটাগরি অগ্রগতি',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              ...categories.map((cat) {
                final total = totalLessonsInCategory(cat);
                final completed =
                    _progress.completedLessonsInCategory(cat);
                final percent = total > 0 ? completed / total : 0.0;
                final allDone = completed >= total;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (allDone)
                            const Icon(Icons.check_circle,
                                color: Colors.green, size: 16)
                          else
                            Icon(Icons.radio_button_unchecked,
                                color: Colors.grey[400], size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(cat,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                          ),
                          Text(
                            '$completed / $total লেসন',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percent,
                          minHeight: 6,
                          backgroundColor: cs.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation(
                              allDone ? Colors.green : cs.primary),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(height: 6),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

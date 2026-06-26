import 'package:flutter/material.dart';
import '../../services/progress_service.dart';
import '../../app.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _progress = ProgressService();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('সেটিংস'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('ডার্ক মোড'),
            value: _progress.isDarkMode,
            onChanged: (v) {
              setState(() {
                _progress.setDarkMode(v);
                WordLearnApp.of(context).toggleTheme();
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.text_fields),
            title: const Text('ফন্ট সাইজ'),
            subtitle: Slider(
              value: _progress.fontSize,
              min: 0.8,
              max: 1.5,
              divisions: 7,
              label: _progress.fontSize.toStringAsFixed(1),
              onChanged: (v) {
                setState(() {
                  _progress.setFontSize(v);
                });
              },
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up),
            title: const Text('সাউন্ড ইফেক্ট'),
            value: _progress.soundEnabled,
            onChanged: (v) {
              setState(() {
                _progress.setSoundEnabled(v);
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.flag),
            title: const Text('দৈনিক লক্ষ্য'),
            trailing: Text(
              '${_progress.dailyGoal} শব্দ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: cs.primary,
              ),
            ),
            onTap: () => _showDailyGoalPicker(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text(
              'প্রগ্রেস রিসেট করুন',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => _showResetConfirmation(context),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('অ্যাপ ভার্সন'),
            trailing: Text('1.0.0'),
          ),
        ],
      ),
    );
  }

  void _showDailyGoalPicker(BuildContext context) {
    final options = [5, 10, 15, 20, 30];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('দৈনিক লক্ষ্য নির্বাচন করুন'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options
              .map((goal) => RadioListTile<int>(
                    title: Text('$goal শব্দ'),
                    value: goal,
                    groupValue: _progress.dailyGoal,
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _progress.setDailyGoal(v);
                        });
                        Navigator.pop(ctx);
                      }
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('প্রগ্রেস রিসেট'),
        content: const Text(
          'আপনি কি নিশ্চিত? এটি আপনার সকল অগ্রগতি মুছে ফেলবে।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          TextButton(
            onPressed: () async {
              await _progress.resetProgress();
              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {});
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('রিসেট করুন'),
          ),
        ],
      ),
    );
  }
}

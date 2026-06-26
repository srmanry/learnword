import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String titleBn;
  final String description;
  final String descriptionBn;
  final IconData icon;
  final int requirement;
  final AchievementType type;

  const Achievement({
    required this.id,
    required this.title,
    required this.titleBn,
    required this.description,
    required this.descriptionBn,
    required this.icon,
    required this.requirement,
    required this.type,
  });
}

enum AchievementType {
  wordsLearned,
  lessonsCompleted,
  streak,
  perfectQuiz,
  gamesPlayed,
  categoriesCompleted,
  totalXp,
}

const List<Achievement> allAchievements = [
  Achievement(id: 'first_word', title: 'First Step', titleBn: 'প্রথম পদক্ষেপ', description: 'Learn your first word', descriptionBn: 'প্রথম শব্দ শিখুন', icon: Icons.emoji_events, requirement: 1, type: AchievementType.wordsLearned),
  Achievement(id: 'word_10', title: 'Word Explorer', titleBn: 'শব্দ অনুসন্ধানী', description: 'Learn 10 words', descriptionBn: '১০টি শব্দ শিখুন', icon: Icons.explore, requirement: 10, type: AchievementType.wordsLearned),
  Achievement(id: 'word_50', title: 'Vocabulary Builder', titleBn: 'শব্দভাণ্ডার নির্মাতা', description: 'Learn 50 words', descriptionBn: '৫০টি শব্দ শিখুন', icon: Icons.construction, requirement: 50, type: AchievementType.wordsLearned),
  Achievement(id: 'word_100', title: 'Word Master', titleBn: 'শব্দ মাস্টার', description: 'Learn 100 words', descriptionBn: '১০০টি শব্দ শিখুন', icon: Icons.workspace_premium, requirement: 100, type: AchievementType.wordsLearned),
  Achievement(id: 'word_200', title: 'Linguist', titleBn: 'ভাষাবিদ', description: 'Learn 200 words', descriptionBn: '২০০টি শব্দ শিখুন', icon: Icons.psychology, requirement: 200, type: AchievementType.wordsLearned),
  Achievement(id: 'word_500', title: 'Scholar', titleBn: 'পণ্ডিত', description: 'Learn 500 words', descriptionBn: '৫০০টি শব্দ শিখুন', icon: Icons.school, requirement: 500, type: AchievementType.wordsLearned),
  Achievement(id: 'lesson_5', title: 'Dedicated Learner', titleBn: 'নিবেদিত শিক্ষার্থী', description: 'Complete 5 lessons', descriptionBn: '৫টি লেসন সম্পন্ন করুন', icon: Icons.menu_book, requirement: 5, type: AchievementType.lessonsCompleted),
  Achievement(id: 'lesson_20', title: 'Study Champion', titleBn: 'স্টাডি চ্যাম্পিয়ন', description: 'Complete 20 lessons', descriptionBn: '২০টি লেসন সম্পন্ন করুন', icon: Icons.military_tech, requirement: 20, type: AchievementType.lessonsCompleted),
  Achievement(id: 'streak_3', title: 'On Fire', titleBn: 'দুর্দান্ত!', description: '3 day streak', descriptionBn: '৩ দিনের স্ট্রিক', icon: Icons.local_fire_department, requirement: 3, type: AchievementType.streak),
  Achievement(id: 'streak_7', title: 'Week Warrior', titleBn: 'সপ্তাহের যোদ্ধা', description: '7 day streak', descriptionBn: '৭ দিনের স্ট্রিক', icon: Icons.whatshot, requirement: 7, type: AchievementType.streak),
  Achievement(id: 'streak_30', title: 'Monthly Master', titleBn: 'মাসিক মাস্টার', description: '30 day streak', descriptionBn: '৩০ দিনের স্ট্রিক', icon: Icons.diamond, requirement: 30, type: AchievementType.streak),
  Achievement(id: 'perfect_1', title: 'Perfectionist', titleBn: 'নিখুঁত', description: 'Get a perfect quiz score', descriptionBn: 'একটি কুইজে পারফেক্ট স্কোর', icon: Icons.stars, requirement: 1, type: AchievementType.perfectQuiz),
  Achievement(id: 'xp_500', title: 'XP Hunter', titleBn: 'XP শিকারী', description: 'Earn 500 XP', descriptionBn: '৫০০ XP অর্জন করুন', icon: Icons.bolt, requirement: 500, type: AchievementType.totalXp),
  Achievement(id: 'xp_2000', title: 'XP Legend', titleBn: 'XP কিংবদন্তি', description: 'Earn 2000 XP', descriptionBn: '২০০০ XP অর্জন করুন', icon: Icons.auto_awesome, requirement: 2000, type: AchievementType.totalXp),
];

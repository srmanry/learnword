import 'package:flutter/material.dart';

class VocabCategory {
  final String id;
  final String nameEn;
  final String nameBn;
  final IconData icon;
  final Color color;
  final String emoji;
  final int order;

  const VocabCategory({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.icon,
    required this.color,
    required this.emoji,
    required this.order,
  });
}

import 'package:flutter/material.dart';

class StatCardModel {
  final String title;
  final String count;
  final Color color;

  StatCardModel({
    required this.title,
    required this.count,
    required this.color,
  });
}

class QuickActionModel {
  final IconData icon;
  final String label;

  QuickActionModel({
    required this.icon,
    required this.label,
  });
}

class PostModel {
  final String title;
  final String author;
  final int comments;

  PostModel({
    required this.title,
    required this.author,
    required this.comments,
  });
}

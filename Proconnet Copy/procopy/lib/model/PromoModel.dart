import 'package:flutter/material.dart';

class PromoModel {
  final String title;
  final String subtitle;
  final String imagePath;
  final Color startColor;
  final Color endColor;

  PromoModel({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.startColor,
    required this.endColor,
  });
}

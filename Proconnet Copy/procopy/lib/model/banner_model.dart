import 'package:flutter/material.dart';

class BannerModel {
  final String title;
  final String subtitle;
  final String imagePath; // optional product or promo image
  final Color startColor;
  final Color endColor;

  BannerModel({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.startColor,
    required this.endColor,
  });
}

import 'package:flutter/material.dart';

// For Stat Cards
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

// For Quick Actions
class QuickActionModel {
  final IconData icon;
  final String label;

  QuickActionModel({
    required this.icon,
    required this.label,
  });
}

// For Top Products
class ProductModel {
  final String name;
  final double price;
  final int stock;

  ProductModel({
    required this.name,
    required this.price,
    required this.stock,
  });

  String? get imageUrl => null;
}

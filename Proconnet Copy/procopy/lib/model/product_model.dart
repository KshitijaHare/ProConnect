import 'package:flutter/material.dart';

class Product {
  final String title;
  final String price;
  final String? imagePath;
  final IconData? imagePlaceholder;
  final bool isGrid;

  Product({
    required this.title,
    required this.price,
    this.imagePath,
    this.imagePlaceholder,
    this.isGrid = false,
  });
}

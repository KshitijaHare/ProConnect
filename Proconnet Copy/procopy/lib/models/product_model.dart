import 'dart:ui';

class ProductModel {
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final String description;

  ProductModel({
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.description, required Color color,
  });
}

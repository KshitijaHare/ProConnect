import 'package:flutter/material.dart';
import '../models/product_model.dart';


class CustomerViewModel {
  // ✅ Categories with network images
  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Incense Sticks',
      'iconUrl':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS-iY0hby3eP94KZdqbDgyIM3PfBRj2JrelpA&s'
    },
    {
      'name': 'Seeds',
      'iconUrl':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSJfMrAqOc2c3Jd0p6nQz0LOgVANdktXxHcZg&s'
    },
    {
      'name': 'Fertilizers',
      'iconUrl':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRoYEVTEuYzkXnyo5lZMStmPxXgOC5QyTnW5Q&s'
    },
    {
      'name': 'Pesticides',
      'iconUrl':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQLwJhORLF96lvLUQMifeza2hoijkkbf7O2Cw&s'
    },
  ];

  // ✅ Banner images
  final List<String> bannerImages = [
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTv0y_09moLsjq5slJG-0Z2n5Ter0RXMBTztA&s',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTv0y_09moLsjq5slJG-0Z2n5Ter0RXMBTztA&s',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTv0y_09moLsjq5slJG-0Z2n5Ter0RXMBTztA&s',
  ];

  // ✅ Product list
  final List<ProductModel> products = [
    ProductModel(
      name: "Incense Sticks",
      price: 1299,
      imageUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS-iY0hby3eP94KZdqbDgyIM3PfBRj2JrelpA&s',
      category: "Incense Sticks",
      color: Colors.white,
      description: "High-quality incense sticks with long-lasting fragrance.",
    ),
    ProductModel(
      name: "Seeds",
      price: 2599,
      imageUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSJfMrAqOc2c3Jd0p6nQz0LOgVANdktXxHcZg&s',
      category: "Seeds",
      color: Colors.white,
      description: "High-quality seeds for a variety of crops.",
    ),
    ProductModel(
      name: "Fertilizers",
      price: 899,
      imageUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRoYEVTEuYzkXnyo5lZMStmPxXgOC5QyTnW5Q&s',
      category: "Fertilizers",
      color: Colors.white,
      description: "Organic fertilizers for healthy plant growth.",
    ),
    ProductModel(
      name: "Pesticides",
      price: 1499,
      imageUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQLwJhORLF96lvLUQMifeza2hoijkkbf7O2Cw&s',
      category: "Pesticides",
      color: Colors.white,
      description: "Effective pesticide for crop protection.",
    ),
  ];
}

//import 'package:procopy/features/company%20dashboard/models.dart';
import 'package:procopy/features/company%20dashboard/models.dart';

class MockDatabase {
  static final List<Category> categories = [
    Category(id: 'c1', companyId: 'comp1', name: 'Incense Stick'),
    Category(id: 'c2', companyId: 'comp1', name: 'Electronics'),
    Category(id: 'c3', companyId: 'comp2', name: 'Clothing'),
    Category(id: 'c4', companyId: 'comp2', name: 'Dairy'),
  ];

  static final List<Product> products = [
    Product(
      id: 'p1',
      categoryId: 'c1',
      companyId: 'comp1',
      name: 'Sandalwood Incense',
      description: 'Relaxing sandalwood fragrance sticks',
      price: '₹120',
    ),
    Product(
      id: 'p2',
      categoryId: 'c2',
      companyId: 'comp1',
      name: 'Bluetooth Speaker',
      description: 'Portable wireless speaker',
      price: '₹1500',
    ),
    Product(
      id: 'p3',
      categoryId: 'c3',
      companyId: 'comp2',
      name: 'Men Casual Shirt',
      description: 'Cotton casual shirt',
      price: '₹799',
    ),
    Product(
      id: 'p4',
      categoryId: 'c4',
      companyId: 'comp2',
      name: 'Fresh Milk',
      description: 'Organic whole milk',
      price: '₹50 per litre',
    ),
  ];

  static Future<List<Category>> getCategories(String companyId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return categories.where((c) => c.companyId == companyId).toList();
  }

  static Future<List<Product>> getProducts(String companyId, String categoryId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return products
        .where((p) => p.companyId == companyId && p.categoryId == categoryId)
        .toList();
  }
}

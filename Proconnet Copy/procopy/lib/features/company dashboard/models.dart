class Category {
  final String id;
  final String companyId;
  final String name;

  Category({
    required this.id,
    required this.companyId,
    required this.name,
  });
}

class Product {
  final String id;
  final String categoryId;
  final String companyId;
  final String name;
  final String description;
  final String price;

  Product({
    required this.id,
    required this.categoryId,
    required this.companyId,
    required this.name,
    required this.description,
    required this.price,
  });
}

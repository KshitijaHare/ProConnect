class ProductModel {
  final String name;
  final double price;
  final String category;
  final String description;
  final String imageUrl;

  ProductModel({
    required this.name,
    required this.price,
    required this.category,
    required this.description,
    required this.imageUrl,
  });
}

List<ProductModel> productList = [];
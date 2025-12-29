class Product {
  final String productName;
  final String sku;
  final String brand;
  final String category;
  final String unit;
  final double price;
  final int packSize;
  final int inventory;
  final String description;
  final String supplier;
  final String offer;
  final bool status;

  Product({
    required this.productName,
    required this.sku,
    required this.brand,
    required this.category,
    required this.unit,
    required this.price,
    required this.packSize,
    required this.inventory,
    required this.description,
    required this.supplier,
    required this.offer,
    required this.status,
  });

  Map<String, dynamic> toMap() => {
        'product_name': productName,
        'sku': sku,
        'brand': brand,
        'category': category,
        'unit': unit,
        'price': price,
        'pack_size': packSize,
        'inventory': inventory,
        'description': description,
        'supplier': supplier,
        'offer': offer,
        'status': status,
      };
}

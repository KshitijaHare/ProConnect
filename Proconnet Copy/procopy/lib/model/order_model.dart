class OrderModel {
  final String orderId;
  final String customerName;
  final String category;
  final String productName;
  final int quantity;
  final double price;
  final String imageUrl;   // 🆕 Added field
  String status;

  OrderModel({
    required this.orderId,
    required this.customerName,
    required this.category,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.imageUrl,
    this.status = 'Pending',
  });
}
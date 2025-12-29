import 'package:flutter/foundation.dart';

class Order {
  final String orderId;
  final String customerName;
  final String productName;
  final int quantity;
  final double totalPrice;
  final String status;
  final DateTime date;

  Order({
    required this.orderId,
    required this.customerName,
    required this.productName,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.date,
  });
}

class OrderData extends ChangeNotifier {
  final List<Order> _orders = [];

  List<Order> get orders => List.unmodifiable(_orders);

  void addOrder({
    required String orderId,
    required String customerName,
    required String productName,
    required int quantity,
    required double totalPrice,
    required String status,
  }) {
    _orders.add(
      Order(
        orderId: orderId,
        customerName: customerName,
        productName: productName,
        quantity: quantity,
        totalPrice: totalPrice,
        status: status,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeOrder(int index) {
    if (index >= 0 && index < _orders.length) {
      _orders.removeAt(index);
      notifyListeners();
    }
  }

  void updateOrderStatus(int index, String newStatus) {
    if (index >= 0 && index < _orders.length) {
      final existing = _orders[index];
      _orders[index] = Order(
        orderId: existing.orderId,
        customerName: existing.customerName,
        productName: existing.productName,
        quantity: existing.quantity,
        totalPrice: existing.totalPrice,
        status: newStatus,
        date: existing.date,
      );
      notifyListeners();
    }
  }
}

import 'package:flutter/material.dart';
import 'order_data.dart';

class OrderDetailScreen extends StatelessWidget {
  final Order? order; // optional

  const OrderDetailScreen({super.key, this.order});

  @override
  Widget build(BuildContext context) {
    // ✅ Default dummy order if no data is passed
    final defaultOrder = Order(
      orderId: "ORD12345",
      customerName: "John Doe",
      productName: "Sample Product",
      quantity: 3,
      totalPrice: 999.99,
      status: "Pending",
      date: DateTime.now(),
    );

    final currentOrder = order ?? defaultOrder;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          shadowColor: Colors.cyanAccent,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Order ID: ${currentOrder.orderId}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Customer: ${currentOrder.customerName}",
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  "Product: ${currentOrder.productName}",
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  "Quantity: ${currentOrder.quantity}",
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  "Total Price: ₹${currentOrder.totalPrice.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  "Status: ${currentOrder.status}",
                  style: TextStyle(
                    fontSize: 16,
                    color:
                        currentOrder.status.toLowerCase() == "delivered"
                            ? Colors.green
                            : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Date: ${currentOrder.date.toLocal().toString().split(' ')[0]}",
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

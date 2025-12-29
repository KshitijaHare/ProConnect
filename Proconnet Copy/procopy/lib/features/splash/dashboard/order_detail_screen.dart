import 'package:flutter/material.dart';
import 'package:procopy/features/splash/salesman%20dashboard/dashboard_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    // Dummy data for demonstration
    final customerName = orderId == 'ORD-01'
        ? 'Alice'
        : orderId == 'ORD-02'
            ? 'Bob'
            : 'Charlie';
    final status = orderId == 'ORD-02' ? 'Delivered' : 'Pending';
    final products = [
      {'name': 'Incense Pack', 'qty': 2, 'price': 50.0},
      {'name': 'Bluetooth Speaker', 'qty': 1, 'price': 1200.0},
    ];

    final total = products.fold<double>(
      0.0,
      (sum, item) => sum + (item['qty'] as int) * (item['price'] as double),
    );

    return Scaffold(
      appBar: AppBar(title: Text('Order Details: $orderId')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Customer: $customerName', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Status: $status', style: TextStyle(fontSize: 16, color: status == 'Delivered' ? Colors.green : Colors.orange)),
            const SizedBox(height: 16),
            const Text('Products:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...products.map((item) => ListTile(
                  title: Text(item['name'] as String),
                  subtitle: Text('Qty: ${item['qty']}'),
                  trailing: Text('₹${item['price']}'),
                )),
            const Divider(),
            Text('Total: ₹$total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const DashboardScreen(username: 'Admin', role: '',)),
                );
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Dashboard'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

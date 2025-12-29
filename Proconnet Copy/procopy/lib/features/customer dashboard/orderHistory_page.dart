import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/cart_screen_cust.dart';
import 'package:procopy/features/customer%20dashboard/home_page_cust.dart';
//import 'package:procopy/home_page.dart';
//import 'main.dart'; // import where CartScreen is defined

class OrderHistoryPage extends StatelessWidget {
  final List<Map<String, dynamic>> orderHistory;

  const OrderHistoryPage({super.key, required this.orderHistory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Orders'),
        backgroundColor: Colors.cyan.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: orderHistory.isEmpty
            ? const Center(
                child: Text(
                  'No orders found!',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              )
            : ListView.builder(
                itemCount: orderHistory.length,
                itemBuilder: (context, index) {
                  final order = orderHistory[index];
                  final orderId = order['id'] ?? 'N/A';
                  final date = order['date'] ?? 'N/A';
                  final total = order['total'] ?? 0;
                  final status = order['status'] ?? 'Ordered';
                  final items = order['items'] ?? [];

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Order #$orderId',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const Spacer(),
                              Text(
                                status,
                                style: TextStyle(
                                    color: status == 'Delivered'
                                        ? Colors.green
                                        : Colors.cyan.shade700,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Date: $date',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Total: ₹$total',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => CartCustmscreen(
                                      orderedItems:
                                          List<Map<String, dynamic>>.from(
                                              items),
                                      totalAmount: total,
                                      currentStep: _getCurrentStep(status), cartItems: [], productImage: '', productName: '', productPrice: 0, 
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.cyan.shade700,
                              ),
                              child: const Text(
                                'Track Order',
                                style: TextStyle(
                                    fontSize: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  int _getCurrentStep(String status) {
    switch (status.toLowerCase()) {
      case 'ordered':
        return 0;
      case 'shipped':
        return 1;
      case 'out for delivery':
        return 2;
      case 'delivered':
        return 3;
      default:
        return 0;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/home_page_cust.dart';
import 'package:procopy/view/customer_home_page.dart'; // ✅ Import your HomePage

class OrdersCustPage extends StatefulWidget {
  const OrdersCustPage({super.key});

  @override
  State<OrdersCustPage> createState() => _OrdersCustPageState();
}

class _OrdersCustPageState extends State<OrdersCustPage> {
  final List<Map<String, dynamic>> orders = [
    {
      'id': 'ORD12345',
      'title': 'Smart Watch',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQbvTVdMbl_6v_d74q1__PLdh4bkoz0MiT5Tg&s',
      'price': 1499,
      'status': 'Delivered',
      'date': 'Oct 20, 2025',
      'progress': 1.0,
    },
    {
      'id': 'ORD67890',
      'title': 'Agarbatti Pack',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQB3Kxp3x78mc8i7cFnkrf_6jL7xqA416m0UA&s',
      'price': 59,
      'status': 'Out for Delivery',
      'date': 'Oct 28, 2025',
      'progress': 0.8,
    },
    {
      'id': 'ORD98231',
      'title': 'Fertilizer Kit',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTmmRTsA6SYuro6AtElrISLpeAzeKA4zhkHFQ&s',
      'price': 249,
      'status': 'Shipped',
      'date': 'Oct 29, 2025',
      'progress': 0.5,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Your Orders',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF00838F),

        // ✅ Back Button Navigates to HomePage
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePage1()),
            );
          },
        ),
      ),
      body:
          orders.isEmpty
              ? const Center(
                child: Text(
                  "No orders placed yet 🛍",
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              )
              : ListView.builder(
                itemCount: orders.length,
                padding: const EdgeInsets.all(12),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  order['image'],
                                  height: 80,
                                  width: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order['title'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Order ID: ${order['id']}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Placed on ${order['date']}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '₹${order['price']}',
                                      style: const TextStyle(
                                        color: const Color(0xFF00838F),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: order['progress'],
                            backgroundColor: Colors.grey[300],
                            color: const Color(0xFF00838F),
                            minHeight: 5,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order['status'],
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color:
                                      order['status'] == 'Delivered'
                                          ? Colors.green
                                          : Colors.orange,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Tracking ${order['id']}... 📦 (Coming Soon)',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.local_shipping_outlined),
                                label: const Text("Track Order"),
                              ),
                            ],
                          ),
                          const Divider(thickness: 1),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.cyan),
                                ),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Reordering ${order['title']}... 🛒',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Buy Again'),
                              ),
                              TextButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Downloading invoice... 🧾 Coming Soon',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('View Invoice'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}

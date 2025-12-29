import 'package:flutter/material.dart';

class OrderTrackingPage extends StatefulWidget {
  final String orderId;
  final List<Map<String, dynamic>> orderedItems;
  final int totalAmount;
  final int currentStep;

  const OrderTrackingPage({
    super.key,
    required this.orderId,
    required this.orderedItems,
    required this.totalAmount,
    this.currentStep = 0,
  });

  @override
  State<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  late int currentStep;
  final List<Map<String, String>> orderSteps = [
    {'title': 'Order Placed', 'subtitle': 'We have received your order'},
    {'title': 'Shipped', 'subtitle': 'Your order is on the way'},
    {'title': 'Out for Delivery', 'subtitle': 'Delivery partner is near you'},
    {'title': 'Delivered', 'subtitle': 'Order delivered successfully'},
  ];

  @override
  void initState() {
    super.initState();
    currentStep = widget.currentStep;
  }

  void advanceStep() {
    if (currentStep < orderSteps.length - 1) {
      setState(() {
        currentStep++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //appBar: AppBar(title: const Text('Track Your Order')
      appBar: AppBar(
        title: const Text('Track Your Order'),
        backgroundColor: const Color(
          0xFF00838F,
        ).withOpacity(0.1), // <-- AppBar background color
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Order ID and total
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order ID: ${widget.orderId}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Total Amount: ₹${widget.totalAmount}',
                    style: const TextStyle(fontSize: 14, color: Colors.cyan),
                  ),
                ],
              ),
            ),
            const Divider(),

            // Horizontal Timeline
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: orderSteps.length,
                itemBuilder: (context, index) {
                  bool isActive = index <= currentStep;
                  return Container(
                    width: 100,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor:
                              isActive ? Colors.green : Colors.cyan[300],
                          child: Icon(
                            index < currentStep
                                ? Icons.check
                                : Icons.local_shipping,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          orderSteps[index]['title']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight:
                                isActive ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          orderSteps[index]['subtitle']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(),

            // Ordered Items
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ordered Items',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...widget.orderedItems.map((item) {
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      child: ListTile(
                        leading: Image.network(
                          item['image'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.image_not_supported);
                          },
                        ),
                        title: Text(item['name']),
                        subtitle: Text('Qty: ${item['quantity']}'),
                        trailing: Text('₹${item['price']}'),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            const Divider(),

            // Map Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTAEhanYp9dkF7swRf44sKf8rnGfm13MidX2g&s',
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      color: Colors.grey[200],
                      child: const Center(child: Text('Map Placeholder')),
                    );
                  },
                ),
              ),
            ),

            // Delivery Person Info
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: NetworkImage(
                      'https://randomuser.me/api/portraits/men/75.jpg',
                    ),
                    onBackgroundImageError: (_, __) {},
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Albert Flores', style: TextStyle(fontSize: 16)),
                      Text('Delivery Partner', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: advanceStep,
                    child: const Text('Next Step'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------- Example Usage ---------------------
// In your main.dart

void main() {
  runApp(const MaterialApp(home: DemoOrderTracking()));
}

class DemoOrderTracking extends StatelessWidget {
  const DemoOrderTracking({super.key});

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> items = [
      {
        'name': 'Wireless Headphones',
        'quantity': 1,
        'price': 2999,
        'image':
            'https://images.unsplash.com/photo-1580894908361-3b4f3ff86d72?auto=format&fit=crop&w=80&q=80',
      },
      {
        'name': 'Smart Watch',
        'quantity': 1,
        'price': 4999,
        'image':
            'https://images.unsplash.com/photo-1579663437221-0b63cd4c3ec7?auto=format&fit=crop&w=80&q=80',
      },
    ];

    return OrderTrackingPage(
      orderId: 'ORD123456',
      orderedItems: items,
      totalAmount: 7998,
      currentStep: 1,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/cheakout_page.dart';

class CartCustmscreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartCustmscreen({
    super.key,
    required this.cartItems,
    required List orderedItems,
    required int totalAmount,
    required int currentStep,
    required String productImage,
    required String productName,
    required int productPrice,
  });

  @override
  State<CartCustmscreen> createState() => _CartCustmscreenState();
}

class _CartCustmscreenState extends State<CartCustmscreen> {
  double get totalAmount {
    double total = 0;
    for (var item in widget.cartItems) {
      double price = 0;
      if (item['price'] is String) {
        price = double.tryParse(item['price']) ?? 0;
      } else if (item['price'] is int || item['price'] is double) {
        price = item['price'].toDouble();
      }
      int quantity = item['quantity'] ?? 1;
      total += (price * quantity);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart 🛒'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        centerTitle: true,
      ),
      body:
          widget.cartItems.isEmpty
              ? const Center(
                child: Text(
                  'Your cart is empty 😔',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              )
              : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.cartItems.length,
                      itemBuilder: (context, index) {
                        final item = widget.cartItems[index];
                        double price = 0;
                        if (item['price'] is String) {
                          price = double.tryParse(item['price']) ?? 0;
                        } else if (item['price'] is int ||
                            item['price'] is double) {
                          price = item['price'].toDouble();
                        }

                        int quantity = item['quantity'] ?? 1;

                        return ListTile(
                          leading: Image.network(
                            item['image'] ?? '',
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                          title: Text(item['name'] ?? 'Unknown Item'),
                          subtitle: Text('₹${price.toStringAsFixed(2)}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () {
                                  setState(() {
                                    if (widget.cartItems[index]['quantity'] >
                                        1) {
                                      widget.cartItems[index]['quantity']--;
                                    }
                                  });
                                },
                              ),
                              Text('$quantity'),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () {
                                  setState(() {
                                    widget.cartItems[index]['quantity']++;
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          'Total: ₹${totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => CheckoutCustmPaymentPage(
                                        cartItems: widget.cartItems,
                                      ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: const Color(
                                0xFF00838F,
                              ).withOpacity(0.1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Proceed to Checkout',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}

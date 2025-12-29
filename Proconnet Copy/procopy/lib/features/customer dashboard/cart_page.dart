import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/cheakout_page.dart';
import 'package:procopy/features/customer%20dashboard/customer_payment_page.dart';

class CartPage extends StatefulWidget {
  final String? productName;
  final String? productImage;
  final int? productPrice;

  const CartPage({
    super.key,
    this.productName,
    this.productImage,
    this.productPrice,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Map<String, dynamic>> cartItems = [];

  @override
  void initState() {
    super.initState();

    // Add product to cart if passed
    if (widget.productName != null &&
        widget.productImage != null &&
        widget.productPrice != null) {
      addToCart(
        widget.productName!,
        widget.productImage!,
        widget.productPrice!,
      );
    }
  }

  void addToCart(String name, String image, int price) {
    // Check if product already exists in cart
    final index = cartItems.indexWhere((item) => item['name'] == name);
    if (index != -1) {
      setState(() {
        cartItems[index]['quantity']++;
      });
    } else {
      setState(() {
        cartItems.add({
          'name': name,
          'image': image,
          'price': price,
          'quantity': 1,
        });
      });
    }
  }

  int get totalAmount {
    int total = 0;
    for (var item in cartItems) {
      final int price =
          item['price'] is int
              ? item['price'] as int
              : int.parse(item['price'].toString());
      final int quantity =
          item['quantity'] is int
              ? item['quantity'] as int
              : int.parse(item['quantity'].toString());
      total += price * quantity;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        backgroundColor: Colors.cyan.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ------------------- Cart Items List -------------------
          Expanded(
            child:
                cartItems.isEmpty
                    ? const Center(
                      child: Text(
                        'Your cart is empty!',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    )
                    : ListView.builder(
                      itemCount: cartItems.length,
                      padding: const EdgeInsets.all(8),
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    item['image'],
                                    height: 100,
                                    width: 100,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(Icons.image, size: 60),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'],
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '₹${item['price']}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Eligible for FREE Delivery',
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                if (item['quantity'] > 1) {
                                                  item['quantity']--;
                                                } else {
                                                  cartItems.removeAt(index);
                                                }
                                              });
                                            },
                                          ),
                                          Text(
                                            '${item['quantity']}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                item['quantity']++;
                                              });
                                            },
                                          ),
                                          const Spacer(),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                cartItems.removeAt(index);
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),

          // ------------------- Price Summary -------------------
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      'Subtotal:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '₹$totalAmount',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'EMI Available · Free Delivery for Prime Members',
                    style: TextStyle(color: Colors.green, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed:
                        cartItems.isEmpty
                            ? null
                            : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Proceeding to checkout...'),
                                  backgroundColor: const Color(0xFF00838F),
                                ),
                              );

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => CustomerPaymentPage(
                                        cartItems: cartItems,
                                      ),
                                ),
                              );
                            },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Proceed to Buy (${cartItems.length} items)',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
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

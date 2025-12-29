import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/retailer%20dashboard/retailer_payment_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RetailerBuyProducts extends StatefulWidget {
  const RetailerBuyProducts({super.key});

  @override
  State<RetailerBuyProducts> createState() => _RetailerBuyProductState();
}

class _RetailerBuyProductState extends State<RetailerBuyProducts> {
  List<Map<String, dynamic>> allProducts = [];
  List<Map<String, dynamic>> cart = [];
  bool loading = true;
  String searchQuery = '';
  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadCart();
    fetchRetailerProducts();
  }

  // ✅ Fetch products directly from Firestore
  Future<void> fetchRetailerProducts() async {
    setState(() => loading = true);
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection("Agency_product").get();

      allProducts =
          snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              'title': data['Product name'] ?? '',
              'description': data['description'] ?? '',
              'image': data['image url'] ?? '',
              'category': data['catogery'] ?? '',
              'price': (data['price'] ?? 0).toDouble(),
              'stock': data['stock'] ?? 0,
              'qty': 1,
            };
          }).toList();

      log("✅ Loaded ${allProducts.length} products");
    } catch (e, st) {
      log("❌ Error: $e\n$st");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading products: $e")));
    }
    if (mounted) setState(() => loading = false);
  }

  // ✅ CART MANAGEMENT
  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('retailer_cart');
    if (saved != null) {
      setState(() {
        cart = List<Map<String, dynamic>>.from(json.decode(saved));
      });
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('retailer_cart', json.encode(cart));
  }

  void addToCart(Map<String, dynamic> product) {
    if (product['stock'] <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product['title']} is out of stock!')),
      );
      return;
    }

    setState(() {
      final index = cart.indexWhere((item) => item['id'] == product['id']);
      if (index != -1) {
        if (cart[index]['qty'] < product['stock']) {
          cart[index]['qty']++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Max stock reached for ${product['title']}'),
            ),
          );
        }
      } else {
        cart.add({...product, 'qty': 1});
      }
    });
    _saveCart();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product['title']} added to cart')),
    );
  }

  double get total =>
      cart.fold(0.0, (sum, i) => sum + ((i['price'] ?? 0) * (i['qty'] ?? 1)));

  void clearCart() {
    setState(() => cart.clear());
    _saveCart();
  }

  // ✅ CART BOTTOM SHEET
  void openCartSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Cart',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              if (cart.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No items in cart'),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return ListTile(
                        leading: Image.network(
                          item['image'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) =>
                                  const Icon(Icons.image_not_supported),
                        ),
                        title: Text(item['title']),
                        subtitle: Text('Qty: ${item['qty']}'),
                        trailing: Text(
                          '₹${(item['price'] * item['qty']).toStringAsFixed(2)}',
                        ),
                      );
                    },
                  ),
                ),
              const Divider(),
              Text(
                'Total: ₹$total',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed:
                    cart.isEmpty
                        ? null
                        : () async {
                          try {
                            final orderId =
                                DateTime.now().millisecondsSinceEpoch
                                    .toString();

                            final currentCart = List<Map<String, dynamic>>.from(
                              cart,
                            );

                            final orderData = {
                              'orderId': orderId,
                              'items': currentCart,
                              'totalAmount': total,
                              'timestamp': FieldValue.serverTimestamp(),
                            };

                            await FirebaseFirestore.instance
                                .collection('retailer_orders')
                                .doc(orderId)
                                .set(orderData);

                            log("✅ Order saved: $orderId");

                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => RetailerPaymentPage(
                                      cartItems: currentCart,
                                      orderId: orderId,
                                      total: total,
                                      product: {},
                                    ),
                              ),
                            );

                            clearCart();
                          } catch (e, st) {
                            log("❌ Firestore save error: $e\n$st");
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Error saving order: $e")),
                            );
                          }
                        },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text('Checkout'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered =
        allProducts.where((p) {
          final title = (p['title'] ?? '').toString().toLowerCase();
          final category = (p['category'] ?? '').toString().toLowerCase();
          final matchesSearch = title.contains(searchQuery.toLowerCase());
          final matchesCategory =
              selectedCategory == 'All' ||
              category == selectedCategory.toLowerCase();
          return matchesSearch && matchesCategory;
        }).toList();

    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan[700],
        title: const Text("Retailer Product Store"),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: openCartSheet,
              ),
              if (cart.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      '${cart.length}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body:
          loading
              ? const Center(
                child: CircularProgressIndicator(color: Colors.cyan),
              )
              : filtered.isEmpty
              ? const Center(child: Text("No products found"))
              : GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final p = filtered[index];
                  return Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                p['image'],
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, __, ___) => const Icon(
                                      Icons.image_not_supported,
                                      color: const Color(0xFF00838F),
                                      size: 60,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            p['title'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.cyan,
                            ),
                          ),
                          Text(
                            p['description'],
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "₹${p['price']}  |  Stock: ${p['stock']}",
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ElevatedButton(
                            onPressed: () => addToCart(p),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.cyan,
                            ),
                            child: const Text('Buy Now'),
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

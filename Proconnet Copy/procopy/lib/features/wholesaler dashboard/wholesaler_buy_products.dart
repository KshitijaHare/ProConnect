import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/agency%20dashboard/payment_page_agency.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholesaler_payment_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WholesalerBuyProduct extends StatefulWidget {
  const WholesalerBuyProduct({super.key});

  @override
  State<WholesalerBuyProduct> createState() => _WholesalerBuyProductState();
}

class _WholesalerBuyProductState extends State<WholesalerBuyProduct> {
  List<Map<String, dynamic>> allProducts = [];
  List<Map<String, dynamic>> cart = [];
  bool loading = true;
  String searchQuery = '';
  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadCart();
    fetchSalesmanProducts();
  }

  // ✅ Fetch products from Firestore
  Future<void> fetchSalesmanProducts() async {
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
              'price': (data['price'] ?? '').toDouble(),
              'stock': data['stock'] ?? '',
              'qty': '',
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

  // ✅ Load and Save Cart
  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('wholesaler_cart');
    if (saved != null) {
      setState(() {
        cart = List<Map<String, dynamic>>.from(json.decode(saved));
      });
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('wholesaler_cart', json.encode(cart));
  }

  // ✅ Add to Cart
  void addToCart(Map<String, dynamic> product) {
    setState(() {
      final index = cart.indexWhere((item) => item['id'] == product['id']);
      if (index != -1) {
        cart[index]['qty']++;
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

  // ✅ Cart Bottom Sheet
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
                        trailing: Text('₹${item['price']}'),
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
                            // 🔹 Create an order document
                            final orderRef =
                                FirebaseFirestore.instance
                                    .collection("wholesaler_orders")
                                    .doc();

                            // 🔹 Prepare order data
                            final orderData = {
                              "orderId": orderRef.id,
                              "timestamp": FieldValue.serverTimestamp(),
                              "totalAmount": total,
                              "itemCount": cart.length,
                              "items":
                                  cart.map((item) {
                                    return {
                                      "productId": item['id'],
                                      "title": item['title'],
                                      "price": item['price'],
                                      "quantity": item['qty'],
                                      "stock": item['stock'],
                                      "category": item['category'],
                                    };
                                  }).toList(),
                            };

                            // 🔹 Save to Firestore
                            await orderRef.set(orderData);
                            log("✅ Order saved with ID: ${orderRef.id}");

                            // 🔹 Save current cart items before clearing
                            final currentCart = List<Map<String, dynamic>>.from(
                              cart,
                            );

                            // 🔹 Navigate to payment page with the cart data
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => WPaymentPage(cartItems: currentCart),
                              ),
                            );

                            // 🔹 Clear cart AFTER successful order creation on payment page (not here)

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Order placed successfully!"),
                              ),
                            );
                          } catch (e) {
                            log("❌ Error saving order: $e");
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Failed to save order: $e"),
                              ),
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
    // 🔹 Filter products by search and category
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

    // 🔹 Collect unique categories
    final categories = [
      'All',
      ...{for (var p in allProducts) (p['category'] ?? 'Uncategorized')},
    ];

    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan[700],
        title: const Text("Wholesaler Product Store"),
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
              : Column(
                children: [
                  // 🔹 Search Bar and Category Filter
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        DropdownButton<String>(
                          value: selectedCategory,
                          items:
                              categories
                                  .map<DropdownMenuItem<String>>(
                                    (c) => DropdownMenuItem<String>(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                          onChanged:
                              (val) => setState(() => selectedCategory = val!),
                        ),
                      ],
                    ),
                  ),

                  // 🔹 Product Grid
                  Expanded(
                    child:
                        filtered.isEmpty
                            ? const Center(child: Text("No products found"))
                            : GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: Image.network(
                                              p['image'],
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (_, __, ___) => const Icon(
                                                    Icons.image_not_supported,
                                                    color: const Color(
                                                      0xFF00838F,
                                                    ),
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
                                            color: const Color(0xFF00838F),
                                          ),
                                        ),
                                        Text(
                                          "₹${p['price']}  |  Stock: ${p['stock']}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        ElevatedButton(
                                          onPressed: () => addToCart(p),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF00838F,
                                            ),
                                          ),
                                          child: const Text('Add to Cart'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                  ),
                ],
              ),
    );
  }
}

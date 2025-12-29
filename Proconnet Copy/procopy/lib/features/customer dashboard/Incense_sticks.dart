import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/customer_payment_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class IncenseSticks extends StatefulWidget {
  final String categoryName;

  const IncenseSticks({super.key, required this.categoryName});

  @override
  State<IncenseSticks> createState() => _IncenseSticksState();
}

class _IncenseSticksState extends State<IncenseSticks> {
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> cart = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
    fetchAllProducts();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('customer_cart');
    if (saved != null) {
      setState(() {
        cart = List<Map<String, dynamic>>.from(json.decode(saved));
      });
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customer_cart', json.encode(cart));
  }

  Future<void> _clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('customer_cart');
    setState(() => cart.clear());
  }

  Future<void> fetchAllProducts() async {
    try {
      final List<Map<String, dynamic>> combined = [];

      double parsePrice(dynamic value) {
        if (value == null) return 0.0;
        if (value is num) return value.toDouble();
        if (value is String) return double.tryParse(value) ?? 0.0;
        return 0.0;
      }

      final agencySnap =
          await FirebaseFirestore.instance.collection("Agency_product").get();
      combined.addAll(
        agencySnap.docs.map((doc) {
          final data = doc.data();
          return {
            "id": doc.id,
            "name": data["Product name"] ?? "Unknown",
            "category": data["catogery"] ?? "",
            "description": data["description"] ?? "",
            "image": data["image url"] ?? "",
            "price": parsePrice(data["price"]),
            "source": "Agency",
          };
        }),
      );

      final wholesalerSnap =
          await FirebaseFirestore.instance.collection("WholesalerData").get();
      combined.addAll(
        wholesalerSnap.docs.map((doc) {
          final data = doc.data();
          return {
            "id": doc.id,
            "name": data["Product name"] ?? "Unknown",
            "category": data["catogery"] ?? "",
            "description": data["description"] ?? "",
            "image": data["image url"] ?? "",
            "price": parsePrice(data["price"]),
            "source": "Wholesaler",
          };
        }),
      );

      final retailerSnap =
          await FirebaseFirestore.instance
              .collection("RetailerAddProduct")
              .get();
      combined.addAll(
        retailerSnap.docs.map((doc) {
          final data = doc.data();
          return {
            "id": doc.id,
            "name": data["Product name"] ?? "Unknown",
            "category": data["catogery"] ?? "",
            "description": data["description"] ?? "",
            "image": data["image url"] ?? "",
            "price": parsePrice(data["price"]),
            "source": "Retailer",
          };
        }),
      );

      setState(() {
        products = combined;
        isLoading = false;
      });

      log("✅ Loaded ${products.length} total products");
    } catch (e, st) {
      log("❌ Error loading products: $e\n$st");
      setState(() => isLoading = false);
    }
  }

  void addToCart(Map<String, dynamic> product) {
    setState(() {
      final existingIndex = cart.indexWhere(
        (item) => item['id'] == product['id'],
      );
      if (existingIndex != -1) {
        cart[existingIndex]['qty'] = (cart[existingIndex]['qty'] ?? 1) + 1;
      } else {
        cart.add({...product, 'qty': 1});
      }
    });
    _saveCart();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${product['name']} added to cart 🛒"),
        backgroundColor: const Color(0xFF00838F),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  /// 🔹 Save cart data to Firestore (customer_orders)
  Future<void> saveOrderToFirestore() async {
    if (cart.isEmpty) return;

    final total = cart.fold(
      0.0,
      (sum, item) => sum + (item['price'] * (item['qty'] ?? 1)),
    );

    final orderData = {
      "items": cart,
      "totalAmount": total,
      "status": "Pending",
      "timestamp": FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection("customer_orders")
        .add(orderData);
    log("✅ Order saved in Firestore with ${cart.length} items");
  }

  void _openCartSheet() {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Your cart is empty")));
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        final total = cart.fold(
          0.0,
          (sum, item) => sum + (item['price'] * (item['qty'] ?? 1)),
        );

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Your Cart",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.cyan),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: cart.length,
                  itemBuilder: (context, index) {
                    final item = cart[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item['image'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(item['name']),
                      subtitle: Text("Qty: ${item['qty']}"),
                      trailing: Text("₹${item['price']}"),
                    );
                  },
                ),
              ),
              const Divider(),
              Text(
                "Total: ₹$total",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  try {
                    // Save cart data into Firestore under "customer_orders"
                    for (var item in cart) {
                      await FirebaseFirestore.instance
                          .collection("customer_orders")
                          .add({
                            "product_id": item["id"],
                            "product_name": item["name"],
                            "price": item["price"],
                            "quantity": item["qty"],
                            "category": item["category"],
                            "source": item["source"],
                            "image": item["image"],
                            "timestamp": FieldValue.serverTimestamp(),
                          });
                    }

                    // Optionally clear the local cart
                    ;
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove("customer_cart");

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("✅ Order placed successfully!"),
                        backgroundColor: const Color(0xFF00838F),
                      ),
                    );

                    // Close cart bottom sheet
                    Navigator.pop(context);

                    // Navigate to payment page with cart data
                    log("CART ITEMS: $cart");
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CustomerPaymentPage(cartItems: cart),
                      ),
                    );

                    // setState(() {
                    //   cart.clear();
                    // });
                  } catch (e) {
                    log("❌ Error saving order: $e");
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Error: $e")));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  "Checkout",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Image.network(
                product['image'],
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => const Icon(
                      Icons.image_not_supported,
                      color: const Color(0xFF00838F),
                    ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${product['price']}',
                  style: const TextStyle(
                    color: const Color(0xFF00838F),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product['source'],
                  style: TextStyle(
                    color: const Color.fromARGB(255, 231, 99, 99),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => addToCart(product),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(160, 56, 154, 163),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "Buy",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        backgroundColor: const Color(0xFF00838F),
        centerTitle: true,
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.shopping_cart,
                  color: Color.fromARGB(255, 193, 215, 216),
                ),
                onPressed: _openCartSheet,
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
          isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Colors.cyan),
              )
              : products.isEmpty
              ? const Center(child: Text("No products found"))
              : Padding(
                padding: const EdgeInsets.all(10),
                child: GridView.builder(
                  itemCount: products.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (_, index) => _buildProductCard(products[index]),
                ),
              ),
    );
  }
}

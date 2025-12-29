import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class WholesalerProduct extends StatefulWidget {
  const WholesalerProduct({super.key});

  @override
  State<WholesalerProduct> createState() => _WholesalerProductState();
}

class _WholesalerProductState extends State<WholesalerProduct> {
  List<Map<String, dynamic>> productList = [];

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  /// 🔹 Fetch data from Firestore
  Future<void> fetchProducts() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection("WholesalerData").get();

      productList =
          snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id; // keep Firestore doc id
            return data;
          }).toList();

      log("Fetched ${productList.length} products from WholesalerAddProduct");
      setState(() {});
    } catch (e) {
      log("Error fetching products: $e");
    }
  }

  /// 🔹 Delete product from Firestore and UI
  Future<void> deleteProduct(String id) async {
    try {
      await FirebaseFirestore.instance
          .collection("WholesalerData")
          .doc(id)
          .delete();

      setState(() {
        productList.removeWhere((p) => p['id'] == id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Product deleted successfully")),
      );
    } catch (e) {
      log("Error deleting product: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to delete product: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        title: const Text("My Products"),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFF00838F), Colors.teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body:
          productList.isEmpty
              ? const Center(
                child: CircularProgressIndicator(color: Colors.cyan),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: productList.length,
                itemBuilder: (context, index) {
                  final product = productList[index];
                  return _productCard(product);
                },
              ),
    );
  }

  /// 🔹 Product Card (Modern Left-Right Layout)
  Widget _productCard(Map<String, dynamic> product) {
    final String name = product['Product name'] ?? 'Unnamed Product';
    final String category = product['catogery'] ?? 'N/A';
    final String description = product['description'] ?? '';
    final String imageUrl =
        product['image url'] ?? 'https://via.placeholder.com/150?text=No+Image';
    final String price = product['price']?.toString() ?? '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.cyan.shade100,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.shade200.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Left - Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl,
              height: 100,
              width: 100,
              fit: BoxFit.cover,
              errorBuilder:
                  (context, error, stackTrace) => Container(
                    height: 100,
                    width: 100,
                    color: Colors.grey.shade200,
                    child: const Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                      size: 40,
                    ),
                  ),
            ),
          ),
          const SizedBox(width: 12),

          // 🔹 Right - Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "🛒 PRODUCT",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "₹ $price",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Category: $category",
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ],
            ),
          ),

          // 🔹 Delete Button
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => deleteProduct(product['id']),
          ),
        ],
      ),
    );
  }
}

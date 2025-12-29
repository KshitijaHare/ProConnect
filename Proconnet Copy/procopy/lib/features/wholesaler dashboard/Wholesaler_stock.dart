import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class WholesalerStockPage extends StatefulWidget {
  const WholesalerStockPage({super.key});

  @override
  State<WholesalerStockPage> createState() => _WholesalerStockPageState();
}

class _WholesalerStockPageState extends State<WholesalerStockPage> {
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _wholesalerOrders = [];

  @override
  void initState() {
    super.initState();
    fetchWholesalerOrders();
  }

  Future<void> fetchWholesalerOrders() async {
    try {
      QuerySnapshot docSnapshot =
          await FirebaseFirestore.instance
              .collection("wholesaler_orders")
              .get();

      List<Map<String, dynamic>> orders = [];
      List<Map<String, dynamic>> products = [];

      for (var doc in docSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        orders.add({
          'id': doc.id,
          'items': data['items'] ?? [],
          'total': data['total'] ?? 0.0,
          'createdAt': data['createdAt'] ?? Timestamp.now(),
          'status': data['status'] ?? 'Pending',
          'orderType': data['orderType'] ?? 'WholesalerOrder',
        });

        if (data['items'] != null && data['items'] is List) {
          for (var item in data['items'] as List) {
            products.add({
              'name': item['title'] ?? 'Unknown Product',
              'price':
                  (item['price'] is int)
                      ? (item['price'] as int).toDouble()
                      : (item['price'] ?? 0.0),
              'stock': item['qty'] ?? 1,
              'category': item['packing'] ?? 'Unknown',
              'company': 'Wholesaler Order',
              'orderId': doc.id,
              'status': data['status'] ?? 'Pending',
              'productId': item['productId'] ?? '',
            });
          }
        }
      }

      setState(() {
        _wholesalerOrders = orders;
        _products = products;
      });

      log("Wholesaler Orders: ${_wholesalerOrders.length}");
      log("Products from orders: ${_products.length}");
    } catch (e) {
      log("Error fetching Wholesaler Orders: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load wholesaler orders: $e')),
      );
    }
  }

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedCategory = "All";
  String _sortOption = "name";

  int get totalProducts => _products.length;
  int get lowStockCount =>
      _products.where((p) => (p["stock"] as int) < 10).length;
  double get totalValue => _products.fold(
    0,
    (sum, item) => sum + ((item["price"] ?? 0) * (item["stock"] ?? 0)),
  );

  List<Map<String, dynamic>> get filteredProducts {
    List<Map<String, dynamic>> results =
        _products
            .where(
              (p) =>
                  (p["name"] ?? "").toString().toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ) &&
                  (_selectedCategory == "All" ||
                      (p["category"] ?? "") == _selectedCategory),
            )
            .toList();

    if (_sortOption == "price") {
      results.sort((a, b) => (a["price"] ?? 0).compareTo(b["price"] ?? 0));
    } else if (_sortOption == "stock") {
      results.sort((a, b) => (a["stock"] ?? 0).compareTo(b["stock"] ?? 0));
    } else if (_sortOption == "company") {
      results.sort(
        (a, b) => (a["company"] ?? "").toString().toLowerCase().compareTo(
          (b["company"] ?? "").toString().toLowerCase(),
        ),
      );
    } else {
      results.sort((a, b) => (a["name"] ?? "").compareTo(b["name"] ?? ""));
    }

    return results;
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text("Order #${order['id']}"),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Status: ${order['status']}"),
                  Text("Total: ₹${order['total']}"),
                  Text("Order Type: ${order['orderType']}"),
                  const SizedBox(height: 16),
                  const Text(
                    "Items:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (order['items'] != null && order['items'] is List)
                    ...(order['items'] as List)
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              "• ${item['title']} - Qty: ${item['qty']} - ₹${item['price']}",
                            ),
                          ),
                        )
                        .toList(),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close"),
              ),
            ],
          ),
    );
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Delete Product"),
            content: const Text(
              "Are you sure you want to delete this product?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  setState(() => _products.removeAt(index));
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Product deleted")),
                  );
                },
                child: const Text("Delete"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan[400],
        title: const Text(
          "Wholesaler Stock",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchWholesalerOrders,
            tooltip: "Refresh Orders",
          ),
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _sortOption = value),
            itemBuilder:
                (context) => const [
                  PopupMenuItem(value: "name", child: Text("Sort by Name")),
                  PopupMenuItem(value: "price", child: Text("Sort by Price")),
                  PopupMenuItem(value: "stock", child: Text("Sort by Stock")),
                  PopupMenuItem(
                    value: "company",
                    child: Text("Sort by Company"),
                  ),
                ],
            icon: const Icon(Icons.sort, color: Colors.white),
          ),
        ],
      ),

      // 🔹 Body — same as Agency UI
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// 🔹 Data Tracker (Added here)
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildTracker(
                      "Total Products",
                      "$totalProducts",
                      Icons.inventory_2_outlined,
                      Colors.cyan,
                    ),
                    _buildTracker(
                      "Low Stock",
                      "$lowStockCount",
                      Icons.warning_amber_rounded,
                      Colors.orange,
                    ),
                    _buildTracker(
                      "Total Value",
                      "₹${totalValue.toStringAsFixed(0)}",
                      Icons.currency_rupee,
                      Colors.green,
                    ),
                  ],
                ),
              ),
            ),

            // if (_wholesalerOrders.isNotEmpty) ...[
            //   Card(
            //     color: Colors.cyan[100],
            //     child: Padding(
            //       padding: const EdgeInsets.all(12.0),
            //       child: Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           const Row(
            //             children: [
            //               Icon(Icons.shopping_cart, color: Colors.cyan),
            //               SizedBox(width: 8),
            //               Text(
            //                 "Wholesaler Orders Summary",
            //                 style: TextStyle(
            //                   fontSize: 18,
            //                   fontWeight: FontWeight.bold,
            //                   color: const Color(0xFF00838F),
            //                 ),
            //               ),
            //             ],
            //           ),
            //           const SizedBox(height: 12),
            //           Row(
            //             children: [
            //               Expanded(
            //                 child: Column(
            //                   children: [
            //                     Text(
            //                       "${_wholesalerOrders.length}",
            //                       style: const TextStyle(
            //                         fontSize: 24,
            //                         fontWeight: FontWeight.bold,
            //                         color: const Color(0xFF00838F),
            //                       ),
            //                     ),
            //                     const Text("Total Orders",
            //                         style: TextStyle(color: Colors.cyan)),
            //                   ],
            //                 ),
            //               ),
            //               Expanded(
            //                 child: Column(
            //                   children: [
            //                     Text(
            //                       "₹${_wholesalerOrders.fold(0.0, (sum, order) => sum + (order['total'] ?? 0.0)).toStringAsFixed(0)}",
            //                       style: const TextStyle(
            //                         fontSize: 24,
            //                         fontWeight: FontWeight.bold,
            //                         color: Colors.green,
            //                       ),
            //                     ),
            //                     const Text("Total Value",
            //                         style: TextStyle(color: Colors.cyan)),
            //                   ],
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ],
            //       ),
            //     ),
            //   ),
            //   const SizedBox(height: 15),
            // ],

            // Search Bar
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.shade100,
                    blurRadius: 3,
                    spreadRadius: 1,
                    offset: const Offset(1, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search, color: Colors.cyan),
                  hintText: "Search products...",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(top: 8),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: Text(
                    "Products from Orders (${filteredProducts.length})",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00838F),
                      fontSize: 16,
                    ),
                  ),
                ),
                DropdownButton<String>(
                  value: _selectedCategory,
                  items: const [
                    DropdownMenuItem(
                      value: "All",
                      child: Text("All Categories"),
                    ),
                    DropdownMenuItem(
                      value: "box packing",
                      child: Text("Box Packing"),
                    ),
                    DropdownMenuItem(
                      value: "pouch packing",
                      child: Text("Pouch Packing"),
                    ),
                    DropdownMenuItem(
                      value: "zipper packing",
                      child: Text("Zipper Packing"),
                    ),
                    DropdownMenuItem(
                      value: "dhoop sticks",
                      child: Text("Dhoop Sticks"),
                    ),
                    DropdownMenuItem(value: "Unknown", child: Text("Unknown")),
                  ],
                  onChanged:
                      (value) => setState(() => _selectedCategory = value!),
                  dropdownColor: Colors.white,
                  icon: const Icon(Icons.filter_alt, color: Colors.cyan),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Product List
            Expanded(
              child:
                  filteredProducts.isEmpty
                      ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: Colors.cyan,
                            ),
                            SizedBox(height: 16),
                            Text(
                              "No products found",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "Orders will appear here after purchases",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                      : ListView.separated(
                        itemCount: filteredProducts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 1),
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          final productIndex = _products.indexOf(product);
                          return ProductCard(
                            product: product,
                            onEdit: () {},
                            onDelete: () => _confirmDelete(productIndex),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTracker(String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
        ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final lowStock = (product["stock"] as int? ?? 0) < 10;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
        border: Border.all(
          color: lowStock ? Colors.red.shade200 : Colors.cyan.shade200,
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product["name"] ?? "Unknown Product",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Text(
                  product["company"] ?? "Unknown Company",
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                ),
                Text(
                  "Category: ${product["category"] ?? "Unknown"}",
                  style: TextStyle(color: Colors.grey[700], fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  "₹${product["price"] ?? 0}",
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  "Stock: ${product["stock"] ?? 0}",
                  style: TextStyle(
                    color: lowStock ? Colors.red : Colors.black54,
                    fontWeight: lowStock ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit, color: Colors.cyan),
                tooltip: "Edit",
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                tooltip: "Delete",
              ),
            ],
          ),
        ],
      ),
    );
  }
}

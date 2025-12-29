import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/agency%20dashboard/agency_buy_screen.dart';

class StocksApage extends StatefulWidget {
  const StocksApage({super.key});

  @override
  State<StocksApage> createState() => _StocksApageState();
}

class _StocksApageState extends State<StocksApage> {
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _agencyOrders = [];

  @override
  void initState() {
    super.initState();
    fetchAgencyOrders();
  }

  Future<void> fetchAgencyOrders() async {
    try {
      QuerySnapshot docSnapshot =
          await FirebaseFirestore.instance.collection("AgencyOrders").get();

      List<Map<String, dynamic>> orders = [];
      List<Map<String, dynamic>> products = [];

      for (var doc in docSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        // Add to orders list
        orders.add({
          'id': doc.id,
          'items': data['items'] ?? [],
          'total': data['total'] ?? 0.0,
          'createdAt': data['createdAt'] ?? Timestamp.now(),
          'status': data['status'] ?? 'Pending',
          'orderType': data['orderType'] ?? 'AgencyOrder',
        });

        // Extract products from order items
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
              'company': 'My Order',
              // 'image': item['image'] ?? '',
              'orderId': doc.id,
              'status': data['status'] ?? 'Pending',
              'productId': item['productId'] ?? '',
            });
          }
        }
      }

      setState(() {
        _agencyOrders = orders;
        _products = products;
      });

      log("AgencyOrders: ${_agencyOrders.length}");
      log("Products from orders: ${_products.length}");
    } catch (e) {
      log("Error fetching AgencyOrders: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load orders: $e')));
    }
  }

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedCategory = "All";
  String _sortOption = "name";

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  // final TextEditingController _imageController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();

  void _showProductDialog({Map<String, dynamic>? product, int? index}) {
    final isEditing = product != null;

    if (isEditing) {
      _nameController.text = product["name"];
      _priceController.text = product["price"].toString();
      _stockController.text = product["stock"].toString();
      // _imageController.text = product["image"];
      _categoryController.text = product["category"];
      _companyController.text = product["company"];
    } else {
      _nameController.clear();
      _priceController.clear();
      _stockController.clear();
      // _imageController.clear();
      _categoryController.clear();
      _companyController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? "Edit Product" : "Add New Product"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: "Product Name",
                    prefixIcon: Icon(Icons.shopping_bag_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _companyController,
                  decoration: const InputDecoration(
                    labelText: "Company",
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Price",
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Stock Quantity",
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: "Category",
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                // TextField(
                //   controller: _imageController,
                //   decoration: const InputDecoration(
                //     labelText: "Image URL (optional)",
                //     prefixIcon: Icon(Icons.image_outlined),
                //   ),
                // ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
              onPressed: () async {
                if (_nameController.text.isNotEmpty &&
                    _companyController.text.isNotEmpty &&
                    _priceController.text.isNotEmpty &&
                    _stockController.text.isNotEmpty &&
                    _categoryController.text.isNotEmpty) {
                  Map<String, dynamic> data = {
                    "name": _nameController.text,
                    "company": _companyController.text,
                    "price": double.tryParse(_priceController.text) ?? 0.0,
                    "stock": int.tryParse(_stockController.text) ?? 0,
                    "category": _categoryController.text,
                    // "image": _imageController.text,
                  };

                  log("$data");

                  await FirebaseFirestore.instance
                      .collection("AgencyPData")
                      .doc(_nameController.text)
                      .set(data);

                  log("data fetched: $data");

                  _nameController.clear();
                  _companyController.clear();
                  _priceController.clear();
                  _stockController.clear();
                  _categoryController.clear();
                  // _imageController.clear();

                  setState(() {});
                  log("data added for: ${_nameController.text}");
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEditing
                          ? "Product updated successfully"
                          : "Product added successfully",
                    ),
                  ),
                );
                Navigator.pop(context);
              },
              child: Text(isEditing ? "Update" : "Add"),
            ),
          ],
        );
      },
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan[400],
        title: const Text(
          "Stock",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchAgencyOrders,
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

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.cyan[400],
        onPressed: () async {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const IncenseShopAgency()),
          );
          log("Navigate to Agency Shop");
        },
        child: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Agency Orders Summary
            if (_agencyOrders.isNotEmpty) ...[
              Card(
                color: Colors.cyan[100],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.shopping_cart, color: Colors.cyan),
                          SizedBox(width: 8),
                          Text(
                            "Agency Orders Summary",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF00838F),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  "${_agencyOrders.length}",
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF00838F),
                                  ),
                                ),
                                const Text(
                                  "Total Orders",
                                  style: TextStyle(color: Colors.cyan),
                                ),
                              ],
                            ),
                          ),
                          // Expanded(
                          //   child: Column(
                          //     children: [
                          //       Text(
                          //         "${_agencyOrders.where((order) => order['status'] == 'Pending').length}",
                          //         style: const TextStyle(
                          //           fontSize: 24,
                          //           fontWeight: FontWeight.bold,
                          //           color: Colors.orange,
                          //         ),
                          //       ),
                          //       const Text(
                          //         "Pending",
                          //         style: TextStyle(color: Colors.cyan),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  "₹${_agencyOrders.fold(0.0, (sum, order) => sum + (order['total'] ?? 0.0)).toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                const Text(
                                  "Total Value",
                                  style: TextStyle(color: Colors.cyan),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder:
                                  (context) => AlertDialog(
                                    title: const Text("All Agency Orders"),
                                    content: SizedBox(
                                      width: double.maxFinite,
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: _agencyOrders.length,
                                        itemBuilder: (context, index) {
                                          final order = _agencyOrders[index];
                                          return Card(
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 4,
                                            ),
                                            child: ListTile(
                                              leading: const Icon(
                                                Icons.shopping_cart,
                                                color: const Color(0xFF00838F),
                                              ),
                                              title: Text(
                                                "Order #${order['id']}",
                                              ),
                                              subtitle: Text(
                                                "₹${order['total']} • ${order['status']} • ${(order['items'] as List).length} items",
                                              ),
                                              trailing: const Icon(
                                                Icons.arrow_forward_ios,
                                                size: 16,
                                              ),
                                              onTap: () {
                                                Navigator.pop(context);
                                                _showOrderDetails(order);
                                              },
                                            ),
                                          );
                                        },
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
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00838F),
                          ),
                          child: const Text("View All Orders"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],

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

            // Filter and Category Row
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

            // Summary Cards
            // Row(
            //   children: [
            //     SummaryCard(
            //       title: "Total Products",
            //       value: "$totalProducts",
            //       color: Colors.blue,
            //       icon: Icons.inventory_2_outlined,
            //     ),
            //     SummaryCard(
            //       title: "Low Stock",
            //       value: "$lowStockCount",
            //       color: Colors.orange,
            //       icon: Icons.warning_amber_rounded,
            //     ),
            //     SummaryCard(
            //       title: "Total Value",
            //       value: "₹${totalValue.toStringAsFixed(0)}",
            //       color: Colors.green,
            //       icon: Icons.attach_money,
            //     ),
            //   ],
            // ),
            const SizedBox(height: 15),

            // Products Grid
            // Products List (Horizontal-style items)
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
                              color: const Color(0xFF00838F),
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
                        separatorBuilder:
                            (_, __) =>
                                const SizedBox(height: 1), // adjust gap here
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          final productIndex = _products.indexOf(product);
                          return ProductCard(
                            product: product,
                            onEdit:
                                () => _showProductDialog(
                                  product: product,
                                  index: productIndex,
                                ),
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
}

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.all(10),
        height: 90,
        decoration: BoxDecoration(
          color: Colors.cyan[300],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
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

    return GestureDetector(
      onTap: () {
        final parentContext = context; // capture current context
        showModalBottomSheet(
          context: parentContext,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder:
              (_) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product["name"] ?? "Unknown Product",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text("Company: ${product["company"] ?? "Unknown"}"),
                    Text("Category: ${product["category"] ?? "Unknown"}"),
                    Text("Price: ₹${product["price"] ?? 0}"),
                    Text("Stock: ${product["stock"] ?? 0}"),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(
                              parentContext,
                            ); // use parentContext here
                            onEdit();
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text("Edit"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00838F),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(
                              parentContext,
                            ); // also use parentContext here
                            onDelete();
                          },
                          icon: const Icon(Icons.delete),
                          label: const Text("Delete"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        );
      },

      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(
            color: lowStock ? Colors.red.shade200 : Colors.cyan.shade200,
            width: 1.2,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left info section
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
                      fontWeight:
                          lowStock ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Action buttons (right side)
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
      ),
    );
  }
}

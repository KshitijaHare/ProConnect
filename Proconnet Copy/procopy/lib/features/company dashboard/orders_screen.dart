import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> with SingleTickerProviderStateMixin {
  String _searchQuery = "";
  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;

  // Define the consistent color palette
  static const Color primaryColor = Color(0xFF00BCD4); // Cyan 500
  static const Color darkPrimaryColor = Color(0xFF00838F); // Dark Cyan
  static const Color backgroundColor = Color(0xFF121212); // Dark background
  static const Color cardColor = Color(0xFF1E1E1E); // Slightly lighter dark card
  static const Color accentColor = Color(0xFFFFCC80); // Light Orange accent

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Helper for status colors
  Color _getStatusColor(String status) {
    final lowerStatus = status.toLowerCase();
    if (lowerStatus.contains('delivered') || lowerStatus.contains('completed')) {
      return Colors.greenAccent;
    } else if (lowerStatus.contains('pending') || lowerStatus.contains('processing')) {
      return accentColor;
    } else if (lowerStatus.contains('cancelled') || lowerStatus.contains('failed')) {
      return Colors.redAccent;
    }
    return primaryColor;
  }

  /// 🔹 Delete order from Firestore
  void _confirmDelete(String orderId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text("Delete Order", style: TextStyle(color: Colors.white)),
        content: const Text("Are you sure you want to delete this order?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: primaryColor)),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection("SalesOrderData")
                  .doc(orderId)
                  .delete();
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Order deleted successfully")),
                );
              }
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Add/Edit order in Firestore
  void _addOrEditOrder({DocumentSnapshot? existingDoc}) {
    final isEdit = existingDoc != null;
    final data = existingDoc?.data() as Map<String, dynamic>? ?? {};

    final orderIdController = TextEditingController(
      text: data['orderId'] ?? '',
    );
    final customerController = TextEditingController(
      text: data['customerName'] ?? '',
    );
    final productController = TextEditingController(
      text: data['productName'] ?? '',
    );
    final statusController = TextEditingController(text: data['status'] ?? '');
    final amountController = TextEditingController(
      text: data['totalPrice']?.toString() ?? '',
    );
    final quantityController = TextEditingController(
      text: data['quantity']?.toString() ?? '1',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: Text(
          isEdit ? "Edit Order" : "Add New Order",
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _buildOrderTextField(
                controller: orderIdController,
                labelText: "Order ID",
                readOnly: isEdit,
              ),
              _buildOrderTextField(
                controller: customerController,
                labelText: "Customer Name",
              ),
              _buildOrderTextField(
                controller: productController,
                labelText: "Product Name",
              ),
              _buildOrderTextField(
                controller: quantityController,
                labelText: "Quantity",
                keyboardType: TextInputType.number,
              ),
              _buildOrderTextField(
                controller: amountController,
                labelText: "Total Price (₹)",
                keyboardType: TextInputType.number,
              ),
              _buildOrderTextField(
                controller: statusController,
                labelText: "Status",
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: primaryColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: darkPrimaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              if (orderIdController.text.isEmpty ||
                  customerController.text.isEmpty ||
                  productController.text.isEmpty) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill all fields")),
                  );
                }
                return;
              }

              final Map<String, dynamic> orderData = {
                "orderId": orderIdController.text.trim(),
                "customerName": customerController.text.trim(),
                "productName": productController.text.trim(),
                "quantity":
                    int.tryParse(quantityController.text.trim()) ?? 1,
                "totalPrice":
                    double.tryParse(amountController.text.trim()) ?? 0.0,
                "status": statusController.text.trim(),
                "date": DateTime.now(),
              };

              final collection = FirebaseFirestore.instance.collection(
                "SalesOrderData",
              );

              if (isEdit) {
                await collection
                    .doc(existingDoc!.id) // Use the Firestore document ID for update
                    .update(orderData);
              } else {
                await collection.doc(orderIdController.text).set(orderData);
              }

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isEdit ? "Order updated successfully" : "Order added successfully"),
                  ),
                );
              }
            },
            child: Text(isEdit ? "Update" : "Add"),
          ),
        ],
      ),
    );
  }

  // Custom Text Field for Dark Theme
  Widget _buildOrderTextField({
    required TextEditingController controller,
    required String labelText,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: primaryColor),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: primaryColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: primaryColor),
          ),
          filled: true,
          fillColor: Colors.black38,
        ),
      ),
    );
  }

  /// 🔹 Show order details
  void _showOrderDetails(Map<String, dynamic> order) {
    final statusColor = _getStatusColor(order['status'] ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: Text(
          'Order #${order['orderId']}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text.rich(
          TextSpan(
            style: const TextStyle(color: Colors.white70, fontSize: 16),
            children: [
              TextSpan(text: 'Customer: ${order['customerName'] ?? "N/A"}\n'),
              TextSpan(text: 'Product: ${order['productName'] ?? "N/A"}\n'),
              TextSpan(text: 'Quantity: ${order['quantity'] ?? 0}\n'),
              const TextSpan(text: 'Status: '),
              TextSpan(
                text: '${order['status'] ?? "Pending"}\n',
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
              ),
              TextSpan(text: 'Amount: ₹${order['totalPrice'] ?? 0}\n'),
              TextSpan(
                  text:
                      'Date: ${(order['date'] as Timestamp?)?.toDate().toString().split(" ")[0] ?? "N/A"}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close", style: TextStyle(color: primaryColor)),
          ),
        ],
      ),
    );
  }

  /// 🔹 Group orders by product name
  Map<String, List<QueryDocumentSnapshot>> _groupByProduct(
      List<QueryDocumentSnapshot> docs) {
    final Map<String, List<QueryDocumentSnapshot>> grouped = {};
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final productName = data['productName'] ?? 'Unknown Product';
      grouped.putIfAbsent(productName, () => []);
      grouped[productName]!.add(doc);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [backgroundColor, darkPrimaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent, // Use the Container's gradient
        appBar: AppBar(
          // ⬅️ Added Back Button
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text(
            'Product Sales Orders',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [darkPrimaryColor, Colors.black54],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        body: FadeTransition(
          opacity: _fadeInAnimation,
          child: Column(
            children: [
              // 🔍 Search Bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search by order ID or product name...',
                    hintStyle: TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: primaryColor),
                    filled: true,
                    fillColor: Colors.black45,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),
              const Divider(color: primaryColor, height: 1),

              // 📦 Firestore Orders List
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("SalesOrderData")
                      .orderBy("date", descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(color: primaryColor));
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                          child: Text(
                        "No orders available",
                        style: TextStyle(color: Colors.white70, fontSize: 18),
                      ));
                    }

                    final allDocs = snapshot.data!.docs;
                    final filteredDocs = allDocs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final id = data['orderId']?.toString().toLowerCase() ?? '';
                      final product = data['productName']?.toString().toLowerCase() ?? '';
                      final query = _searchQuery.toLowerCase();
                      return id.contains(query) || product.contains(query);
                    }).toList();

                    if (filteredDocs.isEmpty && _searchQuery.isNotEmpty) {
                       return Center(
                          child: Text(
                        "No orders found for '$_searchQuery'",
                        style: TextStyle(color: Colors.white70, fontSize: 18),
                      ));
                    }


                    final grouped = _groupByProduct(filteredDocs);

                    return ListView(
                      padding: const EdgeInsets.only(bottom: 80.0),
                      children: grouped.entries.map((entry) {
                        final product = entry.key;
                        final productOrders = entry.value;
                        final totalOrders = productOrders.length;
                        final totalQuantity = productOrders.fold<int>(0, (sum, doc) => sum + ((doc.data() as Map<String, dynamic>)['quantity'] as int? ?? 0));

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Product Group Header (Animated)
                            ScaleTransition(
                              scale: _fadeInAnimation,
                              child: Container(
                                margin: const EdgeInsets.only(top: 16, left: 16, right: 16),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: darkPrimaryColor.withOpacity(0.8),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.category, color: accentColor),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        product,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '$totalOrders Orders ($totalQuantity Units)',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            
                            // Individual Order List
                            ...productOrders.map((doc) {
                              final order = doc.data() as Map<String, dynamic>;
                              final statusColor = _getStatusColor(order['status'] ?? 'pending');
                              final totalPrice = order['totalPrice'] ?? 0;
                              
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                                child: Card(
                                  elevation: 5,
                                  color: cardColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(color: statusColor.withOpacity(0.5)),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(10),
                                    leading: CircleAvatar(
                                      backgroundColor: statusColor.withOpacity(0.2),
                                      child: Icon(Icons.receipt_long, color: statusColor, size: 28),
                                    ),
                                    title: Text(
                                      'Order #${order['orderId']}',
                                      style: const TextStyle(
                                          color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Customer: ${order['customerName'] ?? 'N/A'}',
                                          style: const TextStyle(color: Colors.white70),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              const TextSpan(text: 'Status: ', style: TextStyle(color: Colors.white70)),
                                              TextSpan(
                                                text: order['status'],
                                                style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '₹${totalPrice.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                  color: accentColor,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16),
                                            ),
                                            Text(
                                              'Qty: ${order['quantity'] ?? 1}',
                                              style: const TextStyle(
                                                  color: Colors.white60, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                        // Edit Button
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: primaryColor, size: 20),
                                          tooltip: 'Edit Order',
                                          onPressed: () => _addOrEditOrder(existingDoc: doc),
                                        ),
                                        // Delete Button
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                          tooltip: 'Delete Order',
                                          onPressed: () => _confirmDelete(order['orderId']),
                                        ),
                                      ],
                                    ),
                                    onTap: () => _showOrderDetails(order),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 10), // Spacing after a group
                          ],
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          onPressed: () => _addOrEditOrder(),
          label: const Text('Add New Order'),
          icon: const Icon(Icons.add_shopping_cart),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }
}
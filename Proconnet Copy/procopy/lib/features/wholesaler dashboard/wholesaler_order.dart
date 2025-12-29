import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WholesalerOrdersPage extends StatefulWidget {
  const WholesalerOrdersPage({super.key});

  @override
  State<WholesalerOrdersPage> createState() => _WholesalerOrdersPageState();
}

class _WholesalerOrdersPageState extends State<WholesalerOrdersPage> {
  final Color primaryColor = Colors.cyan.shade600;
  bool isLoading = true;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    fetchCustomerOrders();
  }

  /// 🔹 Fetch all customer orders from Firestore
  Future<void> fetchCustomerOrders() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection("customer_orders").get();

      setState(() {
        orders = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            "id": doc.id,
            "product_name": data["product_name"] ?? "Unknown Product",
            "price": (data["price"] is num)
                ? (data["price"] as num).toDouble()
                : double.tryParse(data["price"].toString()) ?? 0.0,
            "quantity": data["quantity"] ?? 0,
            "image": data["image"] ?? "",
            "category": data["category"] ?? "",
            "source": data["source"] ?? "Unknown",
            "status": data["status"] ?? "Pending",
            "customer_name": data["customer_name"] ?? "Customer",
          };
        }).toList();
        isLoading = false;
      });
    } catch (e) {
      debugPrint("❌ Error loading customer_orders: $e");
      setState(() => isLoading = false);
    }
  }

  /// 🔹 Function to update order status
  Future<void> updateOrderStatus(String docId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection("customer_orders")
          .doc(docId)
          .update({"status": newStatus});
      setState(() {
        final index = orders.indexWhere((o) => o["id"] == docId);
        if (index != -1) orders[index]["status"] = newStatus;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ Order marked as $newStatus"),
          backgroundColor: primaryColor,
        ),
      );
    } catch (e) {
      debugPrint("⚠️ Failed to update status: $e");
    }
  }

  /// 🔹 Confirmation dialog before accepting/rejecting
  Future<void> showStatusDialog(String docId, String action) async {
    final statusColor =
        (action == 'Accepted') ? Colors.green : Colors.redAccent;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          action == 'Accepted' ? "Accept Order" : "Reject Order",
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Are you sure you want to ${action.toLowerCase()} this order?",
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: statusColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await updateOrderStatus(docId, action);
            },
            child: Text(action),
          ),
        ],
      ),
    );
  }

  /// 🔹 Dialog to confirm delivery
  Future<void> confirmDelivery(String docId) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Mark as Delivered"),
        content: const Text("Has this order been delivered to the customer?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("No")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600),
            onPressed: () async {
              Navigator.pop(context);
              await updateOrderStatus(docId, "Delivered");
            },
            child: const Text("Yes, Delivered"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        title: const Text(
          "Customer Orders",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.store, color: Colors.cyan),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyan))
          : orders.isEmpty
              ? Center(
                  child: Text(
                    "No customer orders found.",
                    style: TextStyle(color: primaryColor, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final status = order["status"];

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: status == "Delivered"
                              ? Colors.green
                              : (status == "Rejected"
                                  ? Colors.redAccent
                                  : Colors.cyan),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.cyan.shade100.withOpacity(0.5),
                            blurRadius: 6,
                            offset: const Offset(2, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product Image
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(15),
                              bottomLeft: Radius.circular(15),
                            ),
                            child: Image.network(
                              order["image"],
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                width: 120,
                                height: 120,
                                color: Colors.cyan.shade100,
                                child: Icon(Icons.image,
                                    size: 40, color: primaryColor),
                              ),
                            ),
                          ),
                          // Product Details
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order["product_name"],
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.teal.shade900,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text("Customer: ${order["customer_name"]}",
                                      style: const TextStyle(
                                          color: Colors.black87)),
                                  Text("Source: ${order["source"]}",
                                      style: const TextStyle(
                                          color: Colors.black54)),
                                  Text("Qty: ${order["quantity"]}",
                                      style: const TextStyle(
                                          color: Colors.black54)),
                                  Text(
                                      "Price: ₹${order["price"].toStringAsFixed(2)}",
                                      style: const TextStyle(
                                          color: Colors.black54)),
                                  Text("Status: $status",
                                      style: TextStyle(
                                          color: status == "Delivered"
                                              ? Colors.green
                                              : status == "Rejected"
                                                  ? Colors.redAccent
                                                  : Colors.orange,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 5),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: PopupMenuButton<String>(
                                      icon: Icon(Icons.more_vert,
                                          color: primaryColor),
                                      onSelected: (value) {
                                        if (value == "Accepted" ||
                                            value == "Rejected") {
                                          showStatusDialog(order["id"], value);
                                        } else if (value == "Delivered") {
                                          confirmDelivery(order["id"]);
                                        }
                                      },
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                          value: 'Accepted',
                                          child: Text("Accept"),
                                        ),
                                        PopupMenuItem(
                                          value: 'Rejected',
                                          child: Text("Reject"),
                                        ),
                                        PopupMenuItem(
                                          value: 'Delivered',
                                          child: Text("Mark as Delivered"),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

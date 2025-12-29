// import 'package:flutter/material.dart';
// import '../controller/order_controller.dart';
// import '../model/order_model.dart';

// class WholesalerOrdersPage extends StatefulWidget {
//   const WholesalerOrdersPage({super.key});

//   @override
//   State<WholesalerOrdersPage> createState() => _WholesalerOrdersPageState();
// }

// class _WholesalerOrdersPageState extends State<WholesalerOrdersPage> {
//   final OrderController _orderController = OrderController();
//   String selectedCategory = "All";
  
//   // Define the Cyan theme color
//   final Color primaryColor = Colors.cyan.shade600;

//   @override
//   Widget build(BuildContext context) {
//     List<OrderModel> allOrders = _orderController.getOrders();
//     List<OrderModel> filteredOrders = selectedCategory == "All"
//         ? allOrders
//         : allOrders
//             .where((order) => order.category == selectedCategory)
//             .toList();

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Customer Orders"),
//         backgroundColor: primaryColor, // ✅ Cyan AppBar
//         actions: [
//           PopupMenuButton<String>(
//             icon: const Icon(Icons.filter_list, color: Colors.white), // White icon for contrast
//             onSelected: (value) {
//               setState(() {
//                 selectedCategory = value;
//               });
//             },
//             itemBuilder: (context) => [
//               const PopupMenuItem(value: "All", child: Text("All Categories")),
//               const PopupMenuItem(
//                   value: "Incense Sticks", child: Text("Incense Sticks")),
//               const PopupMenuItem(
//                   value: "Agriculture", child: Text("Agriculture")),
//               const PopupMenuItem(
//                   value: "Electronics", child: Text("Electronics")),
//             ],
//           ),
//         ],
//       ),
//       body: filteredOrders.isEmpty
//           ? Center(
//               child: Text(
//                 "No orders in the '$selectedCategory' category",
//                 style: TextStyle(color: primaryColor, fontSize: 16),
//               ),
//             )
//           : ListView.builder(
//               itemCount: filteredOrders.length,
//               itemBuilder: (context, index) {
//                 OrderModel order = filteredOrders[index];
//                 return Card(
//                   margin: const EdgeInsets.all(10),
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(15)),
//                   elevation: 5,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start, // Align text to start
//                     children: [
//                       ClipRRect(
//                         borderRadius: const BorderRadius.vertical(
//                           top: Radius.circular(15),
//                         ),
//                         child: Image.network(
//                           order.imageUrl, // ✅ Using the network URL from OrderModel
//                           height: 180,
//                           width: double.infinity,
//                           fit: BoxFit.cover,
//                           loadingBuilder: (context, child, loadingProgress) {
//                             if (loadingProgress == null) return child;
//                             return Container(
//                               height: 180,
//                               color: Colors.cyan.shade50, // Light cyan loading background
//                               child: Center(
//                                 child: CircularProgressIndicator(
//                                   color: primaryColor, // Cyan loader
//                                   value: loadingProgress.expectedTotalBytes != null
//                                       ? loadingProgress.cumulativeBytesLoaded /
//                                           loadingProgress.expectedTotalBytes!
//                                       : null,
//                                 ),
//                               ),
//                             );
//                           },
//                           errorBuilder: (context, error, stackTrace) {
//                             return Container(
//                               height: 180,
//                               width: double.infinity,
//                               color: Colors.cyan.shade100, // Light cyan background on error
//                               child: Icon(Icons.broken_image, 
//                                   size: 50, color: primaryColor), // Cyan error icon
//                             );
//                           },
//                         ),
//                       ),
//                       ListTile(
//                         title: Text(order.productName,
//                             style: TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//             color: Colors.teal..shade900)), // ✅ Cyan title
//                         subtitle: Text(
//                           "Customer: ${order.customerName}\n"
//                           "Category: ${order.category}\n"
//                           "Qty: ${order.quantity}\n"
//                           "Price: ₹${order.price.toStringAsFixed(2)}\n" // Format price
//                           "Status: ${order.status}",
//                           style: TextStyle(color: Colors.grey.shade700),
//                         ),
//                         trailing: PopupMenuButton<String>(
//                           icon: Icon(Icons.more_vert, color: primaryColor), // ✅ Cyan icon
//                           onSelected: (value) {
//                             setState(() {
//                               _orderController.updateOrderStatus(
//                                   order.orderId, value);
//                             });
//                           },
//                           itemBuilder: (context) => [
//                             const PopupMenuItem(
//                               value: 'Accepted',
//                               child: Text("Accept"),
//                             ),
//                             const PopupMenuItem(
//                               value: 'Rejected',
//                               child: Text("Reject"),
//                             ),
//                             const PopupMenuItem(
//                               value: 'Delivered',
//                               child: Text("Mark as Delivered"),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RetailerOrdersPage extends StatefulWidget {
  const RetailerOrdersPage({super.key});

  @override
  State<RetailerOrdersPage> createState() => _RetailerOrdersPageState();
}

class _RetailerOrdersPageState extends State<RetailerOrdersPage> {
  final Color primaryColor = Colors.cyan.shade600;
  bool isLoading = true;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    fetchRetailerOrders();
  }

  /// 🔹 Fetch retailer orders from Firestore
  Future<void> fetchRetailerOrders() async {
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
      debugPrint("❌ Error loading retailer_orders: $e");
      setState(() => isLoading = false);
    }
  }

  /// 🔹 Update order status in Firestore
  Future<void> updateOrderStatus(String docId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection("retailer_orders")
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

  /// 🔹 Confirmation dialog before accept/reject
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
          "Retailer Orders",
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
                    "No retailer orders found.",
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
                                  Text("Category: ${order["category"]}",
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

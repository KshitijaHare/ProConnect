// file: orders_sales_screen.dart
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 🔹 Main Page with Bottom Navigation
// class OrdersMainPage extends StatefulWidget {
//   const OrdersMainPage({super.key});

//   @override
//   State<OrdersMainPage> createState() => _OrdersMainPageState();
// }

// class _OrdersMainPageState extends State<OrdersMainPage> {
//   int _currentIndex = 1;

//   final List<Widget> _pages = const [
//     DashboardScreen(),
//     OrdersSalesScreen(),
//     ProfileScreen(),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _pages[_currentIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         selectedItemColor: Colors.cyan[700],
//         unselectedItemColor: Colors.grey,
//         showUnselectedLabels: true,
//         type: BottomNavigationBarType.fixed,
//         onTap: (index) => setState(() => _currentIndex = index),
//         items: const [
//           BottomNavigationBarItem(
//               icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
//           BottomNavigationBarItem(
//               icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
//           BottomNavigationBarItem(
//               icon: Icon(Icons.person_outline), label: 'Profile'),
//         ],
//       ),
//     );
//   }
// }

/// 🔹 Orders Screen
class OrdersSalesScreen extends StatefulWidget {
  const OrdersSalesScreen({super.key});

  @override
  State<OrdersSalesScreen> createState() => _OrdersSalesScreenState();
}

class _OrdersSalesScreenState extends State<OrdersSalesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatTimestamp(dynamic ts) {
    if (ts is Timestamp) {
      return DateFormat('dd MMM yyyy, hh:mm a').format(ts.toDate());
    } else {
      return "N/A";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        title: const Text('Agency Orders'),
        backgroundColor: Colors.cyan[700],
        elevation: 4,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection("AgencyOrders")
                .orderBy("createdAt", descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.cyan),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No agency orders yet.\nPlace an order to get started.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final data = orders[index].data() as Map<String, dynamic>;
              final items = (data["items"] ?? []) as List<dynamic>;
              final total = (data["total"] ?? 0).toDouble();
              final status = data["status"] ?? "Pending";
              final createdAt = data["createdAt"];
              final orderId = orders[index].id;
              final products = items
                  .map((e) => e["title"] ?? "")
                  .take(3)
                  .join(", ");

              final animation = CurvedAnimation(
                parent: _controller,
                curve: Interval(
                  (index / orders.length),
                  1.0,
                  curve: Curves.easeOutBack,
                ),
              );

              _controller.forward();

              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.2),
                    end: Offset.zero,
                  ).animate(animation),
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    margin: const EdgeInsets.only(bottom: 14),
                    elevation: 6,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.cyan[100],
                        child: Icon(
                          status == "Delivered"
                              ? Icons.check_circle
                              : Icons.pending_actions,
                          color:
                              status == "Delivered"
                                  ? Colors.green
                                  : Colors.orange,
                          size: 30,
                        ),
                      ),
                      title: Text(
                        "Order #$orderId",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: const Color(0xFF00838F),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Products: $products",
                              style: const TextStyle(color: Colors.black87),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Total: ₹${total.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: const Color(0xFF00838F),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Date: ${_formatTimestamp(createdAt)}",
                              style: const TextStyle(color: Colors.black54),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Status: $status",
                              style: TextStyle(
                                color:
                                    status == "Delivered"
                                        ? Colors.green
                                        : Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.info_outline,
                          color: Colors.cyan,
                        ),
                        onPressed:
                            () => _showOrderDetails(context, data, orderId),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 🔹 Order Details Popup
  void _showOrderDetails(
    BuildContext context,
    Map<String, dynamic> orderData,
    String orderId,
  ) {
    final items = (orderData["items"] ?? []) as List<dynamic>;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Order Details',
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Order #$orderId",
                    style: const TextStyle(
                      fontSize: 15,
                      color: const Color(0xFF00838F),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.redAccent),
                    onPressed:
                        () => Navigator.of(context).pop(), // ✅ Close popup
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item["image"] ?? "",
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => const Icon(
                                Icons.image_not_supported,
                                color: Colors.cyan,
                              ),
                        ),
                      ),
                      title: Text(
                        item["title"] ?? "Unnamed",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan,
                        ),
                      ),
                      subtitle: Text(
                        "Qty: ${item["qty"] ?? 1}  |  ₹${item["price"]}",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 🔹 Dummy Dashboard Page
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: Colors.cyan[700],
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          "Welcome to the Dashboard",
          style: TextStyle(fontSize: 18, color: Colors.cyan),
        ),
      ),
    );
  }
}

/// 🔹 Dummy Profile Page
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.cyan[700],
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          "Your Profile Details will appear here.",
          style: TextStyle(fontSize: 18, color: Colors.cyan),
        ),
      ),
    );
  }
}

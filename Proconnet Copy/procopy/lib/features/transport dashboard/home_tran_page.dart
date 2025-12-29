import 'package:flutter/material.dart';
import 'package:procopy/features/notifications/transporter_notifiication.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:procopy/features/transport%20dashboard/tran_terms_page.dart';
import 'package:procopy/features/transport%20dashboard/tran_wallet_page.dart';
import 'package:procopy/features/transport%20dashboard/trans_profile_page.dart';
import 'package:procopy/features/transport%20dashboard/transport_notification.dart';

class TransporterHomePage extends StatelessWidget {
  const TransporterHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> orders = [
      {
        "orderId": "ORD201",
        "productName": "Sandalwood Incense Sticks",
        "quantity": 50,
        "totalPrice": 1500,
        "status": "Pending",
        "orderedByRole": "Retailer",
        "supplierRole": "Wholesaler",
      },
      {
        "orderId": "ORD202",
        "productName": "Rose Fragrance Incense Sticks",
        "quantity": 40,
        "totalPrice": 1200,
        "status": "In Transit",
        "orderedByRole": "Customer",
        "supplierRole": "Agency",
      },
      {
        "orderId": "ORD203",
        "productName": "Jasmine Incense Sticks",
        "quantity": 60,
        "totalPrice": 1800,
        "status": "Delivered",
        "orderedByRole": "Wholesaler",
        "supplierRole": "Company",
      },
      {
        "orderId": "ORD204",
        "productName": "Lavender Incense Sticks",
        "quantity": 45,
        "totalPrice": 1350,
        "status": "Pending",
        "orderedByRole": "Retailer",
        "supplierRole": "Wholesaler",
      },
      {
        "orderId": "ORD205",
        "productName": "Patchouli Incense Sticks",
        "quantity": 70,
        "totalPrice": 2100,
        "status": "In Transit",
        "orderedByRole": "Customer",
        "supplierRole": "Agency",
      },
      {
        "orderId": "ORD206",
        "productName": "Frankincense Incense Sticks",
        "quantity": 80,
        "totalPrice": 2400,
        "status": "Delivered",
        "orderedByRole": "Retailer",
        "supplierRole": "Company",
      },
    ];

    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00838F),
        title: const Text(
          'Transporter Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TransportNotificationsPage(),
                ),
              );
            },
          ),
        ],
      ),

      // Drawer Section
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.cyan),
              child: Center(
                child: Text(
                  'Transporter Menu',
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),

            // 🏠 Home
            ListTile(
              leading: const Icon(Icons.home, color: Colors.cyan),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TransporterHomePage(),
                  ),
                );
              },
            ),

            // 👤 Profile
            ListTile(
              leading: const Icon(Icons.person, color: Colors.cyan),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TransporterProfilePage(),
                  ),
                );
              },
            ),

            // 💰 Wallet
            ListTile(
              leading: const Icon(
                Icons.account_balance_wallet,
                color: Colors.cyan,
              ),
              title: const Text('Wallet'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TransporterWalletPage(),
                  ),
                );
              },
            ),

            // 💬 Forum
            ListTile(
              leading: const Icon(Icons.forum, color: Colors.cyan),
              title: const Text('Forum'),
              // onTap: () {
              //   Navigator.pop(context);
              //   Navigator.push(
              //     context,
              //     MaterialPageRoute(builder: (context) => ForumPage()),
              //   );
              // },
            ),

            // 📜 Terms
            ListTile(
              leading: const Icon(Icons.description, color: Colors.cyan),
              title: const Text('Terms & Conditions'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TransporterTermsConditionsPage(),
                  ),
                );
              },
            ),

            const Divider(),

            // 🚪 Logout
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder:
                      (context) => AlertDialog(
                        title: const Text('Logout'),
                        content: const Text(
                          'Are you sure you want to log out?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProLoginPage(),
                                ),
                              );
                            },
                            child: const Text(
                              'Logout',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                );
              },
            ),
          ],
        ),
      ),

      // Body Section
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Upcoming Orders",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF00838F),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: orders.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => _buildOrderDetailsPopup(context, order),
                      );
                    },
                    child: Card(
                      color: Colors.white,
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order["productName"],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.cyan,
                              ),
                            ),
                            Text(
                              "Order ID: ${order["orderId"]}",
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              "Qty: ${order["quantity"]}",
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              "Price: ₹${order["totalPrice"]}",
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              "Status: ${order["status"]}",
                              style: TextStyle(
                                fontSize: 14,
                                color:
                                    order["status"] == "Pending"
                                        ? Colors.orange
                                        : order["status"] == "In Transit"
                                        ? Colors.blue
                                        : Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Popup for order details
  Widget _buildOrderDetailsPopup(
    BuildContext context,
    Map<String, dynamic> order,
  ) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  "Order Details",
                  style: TextStyle(
                    color: const Color(0xFF00838F),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildDetailRow("Order ID", order["orderId"]),
              _buildDetailRow("Product", order["productName"]),
              _buildDetailRow("Quantity", "${order["quantity"]}"),
              _buildDetailRow("Total Price", "₹${order["totalPrice"]}"),
              _buildDetailRow("Status", order["status"]),
              _buildDetailRow("Ordered By", order["orderedByRole"]),
              _buildDetailRow("Supplier", order["supplierRole"]),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00838F),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("✅ Order Accepted!"),
                          backgroundColor: const Color(0xFF00838F),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_circle, color: Colors.white),
                    label: const Text(
                      "Accept",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("❌ Order Rejected!"),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    },
                    icon: const Icon(Icons.cancel, color: Colors.white),
                    label: const Text(
                      "Reject",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              "$title:",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.cyan,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(value, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

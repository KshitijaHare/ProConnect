import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// Note: Shimmer package is typically used here, but for a standalone example,
// I'll create a basic Shimmer-like loading effect without external packages.

// Helper function to convert hex color string to Color object
Color hexToColor(String hexString) {
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
  buffer.write(hexString.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

class SalesmanNotificationsPage extends StatelessWidget {
  final String salesmanId;
  const SalesmanNotificationsPage({required this.salesmanId, super.key});

  // Define colors for the dark cyan theme
  static final Color primaryColor = Colors.cyan.shade700;
  static final Color secondaryColor = hexToColor(
    '#004d40',
  ); // Deep Teal/Dark Green

  // ✅ Accept Order (Functionality kept as is)
  Future<void> _acceptOrder(
    BuildContext context,
    Map<String, dynamic> orderData,
  ) async {
    final orderId = orderData['orderId'];
    final agencyId = orderData['agencyId'];

    if (agencyId == null || agencyId.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: agencyId missing in order!')),
      );
      debugPrint('❌ agencyId missing in order: $orderData');
      return;
    }

    try {
      // ✅ Update order status
      await FirebaseFirestore.instance
          .collection('AgencyOrders')
          .doc(orderId)
          .update({
            'status': 'Accepted by Salesman',
            'acceptedBy': salesmanId,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      // ✅ Notify Agency
      await FirebaseFirestore.instance.collection('AgencyNotifications').add({
        'agencyId': agencyId,
        'orderId': orderId,
        'title': 'Order Accepted',
        'message': 'Your order $orderId has been accepted by the salesman.',
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'unread',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order $orderId accepted and agency notified.')),
      );
    } catch (e) {
      debugPrint('❌ Error accepting order: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error accepting order: $e')));
    }
  }

  // ✅ Reject Order (Functionality kept as is)
  Future<void> _rejectOrder(
    BuildContext context,
    Map<String, dynamic> orderData,
  ) async {
    final orderId = orderData['orderId'];
    final agencyId = orderData['agencyId'];

    if (agencyId == null || agencyId.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: agencyId missing in order!')),
      );
      debugPrint('❌ agencyId missing in order: $orderData');
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('AgencyOrders')
          .doc(orderId)
          .update({
            'status': 'Rejected by Salesman',
            'updatedAt': FieldValue.serverTimestamp(),
          });

      await FirebaseFirestore.instance.collection('AgencyNotifications').add({
        'agencyId': agencyId,
        'orderId': orderId,
        'title': 'Order Rejected',
        'message': 'Your order $orderId has been rejected by the salesman.',
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'unread',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order $orderId rejected and agency notified.')),
      );
    } catch (e) {
      debugPrint('❌ Error rejecting order: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error rejecting order: $e')));
    }
  }

  // Helper Widget for the Loading/Shimmer State
  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: 5,
      itemBuilder:
          (context, index) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Colors.grey.shade200,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 140,
                    height: 14,
                    color: Colors.grey.shade100,
                  ),
                ],
              ),
            ),
          ),
    );
  }

  // Helper Widget to determine background color based on status
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange.shade100;
      case 'Accepted by Salesman':
        return Colors.green.shade100;
      case 'Rejected by Salesman':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  // Helper Widget to determine icon based on status
  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Pending':
        return Icons.access_time_filled;
      case 'Accepted by Salesman':
        return Icons.check_circle_rounded;
      case 'Rejected by Salesman':
        return Icons.cancel_rounded;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- AppBar with Gradient Background ---
      appBar: AppBar(
        title: const Text(
          'Agency Orders',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, secondaryColor], // Dark Cyan to Deep Teal
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // --- Body Content ---
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance
                .collection('AgencyOrders')
                .orderBy('createdAt', descending: true)
                // 💡 OPTIMIZATION: Filter orders relevant to the salesman if possible
                // .where('salesmanId', isEqualTo: salesmanId)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState(); // Show shimmer effect while loading
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading data: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 80,
                    color: primaryColor.withOpacity(0.5),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No new orders found.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final orderId = data['orderId'] ?? 'N/A';
              final items = List.from(data['items'] ?? []);
              final total = data['total'] ?? 0;
              final status = data['status'] ?? 'Pending';
              final date = (data['createdAt'] as Timestamp?)?.toDate();
              final formatted =
                  date != null
                      ? DateFormat('dd MMM yyyy, hh:mm a').format(date)
                      : 'N/A';

              final statusColor = _getStatusColor(status);
              final statusIcon = _getStatusIcon(status);

              // 🌟 Animated Container for subtle list entry animation
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                  border: Border.all(
                    color: statusColor,
                    width: 2,
                  ), // Status border
                ),

                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  // --- Header ---
                  leading: CircleAvatar(
                    backgroundColor: primaryColor,
                    child: Text(
                      '#${orderId.toString().substring(orderId.toString().length - 4)}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  title: Text(
                    'Order ID: $orderId',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  // --- Subtitle with Status and Date ---
                  subtitle: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Text(
                      //   'Agency: ${data['agencyName'] ?? 'N/A'}',
                      //   style: const TextStyle(fontSize: 13, color: Colors.black54)),
                      Row(
                        children: [
                          Icon(
                            statusIcon,
                            color: primaryColor.withOpacity(0.8),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            status,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // --- Order Details Content ---
                  children: [
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    // Date and Agency ID
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date: $formatted',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            'Agency ID: ${data['agencyId'] ?? 'N/A'}',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Item List
                    ...items.map(
                      (i) => ListTile(
                        dense: true,
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: Colors.grey.shade100,
                          ),
                          child:
                              i['image'] != null && i['image'].isNotEmpty
                                  ? ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: Image.network(
                                      i['image'],
                                      width: 40,
                                      height: 40,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (c, o, s) => const Icon(
                                            Icons.inventory_2,
                                            size: 20,
                                          ),
                                    ),
                                  )
                                  : const Icon(
                                    Icons.inventory_2,
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                        ),
                        title: Text(
                          i['title'] ?? 'Unknown Item',
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: Text(
                          'Qty: ${i['qty']} • ₹${i['price'].toStringAsFixed(2)}',
                          style: TextStyle(
                            color: secondaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                    // Total
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Grand Total:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '₹${(total as num).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Action Buttons (Only visible for Pending status)
                    if (status == 'Pending')
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          top: 8,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _acceptOrder(context, data),
                                icon: const Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Accept',
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade600,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _rejectOrder(context, data),
                                icon: const Icon(
                                  Icons.cancel,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Reject',
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade600,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 10),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransportNotificationsPage extends StatefulWidget {
  const TransportNotificationsPage({super.key});

  @override
  State<TransportNotificationsPage> createState() =>
      _TransportNotificationsPageState();
}

class _TransportNotificationsPageState
    extends State<TransportNotificationsPage> {
  Future<void> _markAsRead(String docId) async {
    await FirebaseFirestore.instance
        .collection('TransportNotifications')
        .doc(docId)
        .update({'status': 'read'});
  }

  Future<void> _markAsDelivered(
    BuildContext context,
    String orderId,
    String docId,
  ) async {
    try {
      // Update transport notification status
      await FirebaseFirestore.instance
          .collection('TransportNotifications')
          .doc(docId)
          .update({
            'status': 'Delivered',
            'deliveredAt': FieldValue.serverTimestamp(),
          });

      // Update order in AgencyOrders
      await FirebaseFirestore.instance
          .collection('AgencyOrders')
          .doc(orderId)
          .update({'status': 'Delivered to Agency'});

      // Notify Agency that their order is delivered
      await FirebaseFirestore.instance.collection('AgencyNotifications').add({
        'title': 'Order Delivered',
        'message': 'Your order $orderId has been delivered successfully.',
        'orderId': orderId,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'unread',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order $orderId marked as delivered.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating delivery: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transport Notifications'),
        backgroundColor: Colors.cyan[700],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance
                .collection('TransportNotifications')
                .orderBy('timestamp', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No transport notifications yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final docId = docs[index].id;
              final title = data['title'] ?? 'Notification';
              final message = data['message'] ?? '';
              final orderId = data['orderId'] ?? '';
              final status = data['status'] ?? 'unread';
              final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
              final formattedTime =
                  timestamp != null
                      ? DateFormat('dd MMM yyyy, hh:mm a').format(timestamp)
                      : 'Unknown time';
              final isUnread = status == 'unread';

              return Card(
                color: isUnread ? Colors.cyan[50] : Colors.white,
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  onTap: () => _markAsRead(docId),
                  leading: Icon(
                    Icons.local_shipping,
                    color: Colors.cyan[700],
                    size: 30,
                  ),
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(message),
                      const SizedBox(height: 5),
                      Text(
                        'Order ID: $orderId',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  trailing:
                      status == 'unread'
                          ? ElevatedButton(
                            onPressed:
                                () => _markAsDelivered(context, orderId, docId),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Mark Delivered'),
                          )
                          : Text(
                            status,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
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
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AgencyNotificationsPage extends StatefulWidget {
  final String agencyId;
  const AgencyNotificationsPage({required this.agencyId, super.key});

  @override
  State<AgencyNotificationsPage> createState() =>
      _AgencyNotificationsPageState();
}

class _AgencyNotificationsPageState extends State<AgencyNotificationsPage> {
  Future<void> _markAsRead(String docId) async {
    await FirebaseFirestore.instance
        .collection('AgencyNotifications')
        .doc(docId)
        .update({
          'status': 'read',
          'agencyId':
              widget.agencyId, // ✅ Ensure agencyId is stored in each doc
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Agency Notifications',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.cyan[700],
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance
                .collection('AgencyNotifications')
                .where('agencyId', isEqualTo: widget.agencyId)
                .orderBy('timestamp', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No notifications yet',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final notifications = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final data = notifications[index].data();
              final docId = notifications[index].id;
              final title = data['title'] ?? 'Notification';
              final message = data['message'] ?? '';
              final orderId = data['orderId'] ?? 'N/A';
              final status = data['status'] ?? 'unread';
              final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

              final formattedTime =
                  timestamp != null
                      ? DateFormat('dd MMM yyyy, hh:mm a').format(timestamp)
                      : 'Unknown time';

              final isUnread = status == 'unread';
              final isRejected = title.toLowerCase().contains('rejected');
              final isDelivered = title.toLowerCase().contains('delivered');

              IconData icon = Icons.notifications;
              Color iconColor = Colors.cyan[700]!;

              if (isRejected) {
                icon = Icons.cancel;
                iconColor = Colors.red;
              } else if (isDelivered) {
                icon = Icons.local_shipping;
                iconColor = Colors.green;
              } else if (title.toLowerCase().contains('accepted')) {
                icon = Icons.check_circle;
                iconColor = Colors.green;
              }

              return GestureDetector(
                onTap: () => _markAsRead(docId),
                child: Card(
                  color: isUnread ? Colors.cyan[50] : Colors.white,
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(icon, color: iconColor, size: 32),
                    title: Text(
                      title,
                      style: TextStyle(
                        fontWeight:
                            isUnread ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(message, style: const TextStyle(fontSize: 14)),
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
                        isUnread
                            ? const Icon(
                              Icons.circle,
                              color: const Color(0xFF00838F),
                              size: 10,
                            )
                            : const Icon(
                              Icons.done,
                              color: Colors.grey,
                              size: 18,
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

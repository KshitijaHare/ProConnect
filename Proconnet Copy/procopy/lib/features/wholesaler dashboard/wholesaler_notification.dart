import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 🔹 Notification Model
class NotificationModel {
  final String id; // Firestore document ID
  final String sender;
  final String title;
  final String description;
  final String? imageUrl;
  final String date;

  NotificationModel({
    required this.id,
    required this.sender,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.date,
  });

  factory NotificationModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      sender: map['sender'] ?? 'Unknown',
      title: map['title'] ?? 'No Title',
      description: map['description'] ?? 'No Description',
      imageUrl: map['imageUrl'],
      date: map['date'] ?? '',
    );
  }
}

/// --------------------------------------------------------------------------
/// 🔹 Wholesaler Notifications Page (Real-time)
/// --------------------------------------------------------------------------
class WholesalerNotificationsPage extends StatefulWidget {
  const WholesalerNotificationsPage({super.key});

  @override
  State<WholesalerNotificationsPage> createState() =>
      _WholesalerNotificationsPageState();
}

class _WholesalerNotificationsPageState
    extends State<WholesalerNotificationsPage> {
  Stream<QuerySnapshot>? _notificationStream;

  @override
  void initState() {
    super.initState();
    // 🔹 Real-time stream of notifications (latest first)
    _notificationStream =
        FirebaseFirestore.instance
            .collection('notifications')
            .orderBy('date', descending: true)
            .snapshots();
  }

  /// 🔹 Format readable date
  String _formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);
      return DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
    } catch (e) {
      return date;
    }
  }

  /// 🔹 Delete notification with colorful SnackBars
  Future<void> _deleteNotification(String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(docId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "✅ Notification deleted successfully",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      log("Error deleting notification: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "❌ Error deleting notification",
            style: TextStyle(color: Colors.red),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        title: const Text("Wholesaler Notifications"),
        centerTitle: true,
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        elevation: 3,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _notificationStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.cyan),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                "Error loading notifications",
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No notifications found",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final notifications =
              snapshot.data!.docs
                  .map((doc) => NotificationModel.fromDoc(doc))
                  .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notif = notifications[index];
              return Card(
                elevation: 5,
                margin: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [Colors.white, Colors.cyan.shade50],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// 🔹 Notification Image
                      if (notif.imageUrl != null && notif.imageUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            notif.imageUrl!,
                            height: 80,
                            width: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 80,
                                width: 80,
                                decoration: BoxDecoration(
                                  color: Colors.cyan.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.image_not_supported,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),
                        )
                      else
                        Container(
                          height: 80,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Colors.cyan.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_active_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),

                      const SizedBox(width: 12),

                      /// 🔹 Notification Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notif.sender,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notif.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notif.description,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(
                                _formatDate(notif.date),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// 🔹 Delete Icon (Top Right)
                      IconButton(
                        icon: const Icon(
                          Icons.delete_forever_rounded,
                          color: Colors.redAccent,
                          size: 28,
                        ),
                        onPressed: () {
                          _deleteNotification(notif.id);
                        },
                      ),
                    ],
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

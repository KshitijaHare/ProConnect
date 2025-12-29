// file: features/notifications/notificationservice.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final _db = FirebaseFirestore.instance;

  // Stream notifications for a specific user
  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsStream(String userId) {
  return FirebaseFirestore.instance
      .collection('Notifications')
      .where('receiverId', isEqualTo: userId)
      .snapshots();
}


  // Send a new notification
  Future<void> sendNotification({
    required String receiverId,
    required String senderId,
    required String message,
    required String type,
    required String orderId,
  }) async {
    await _db.collection('Notifications').add({
      'receiverId': receiverId,
      'senderId': senderId,
      'message': message,
      'type': type,
      'orderId': orderId,
      'isRead': false,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Mark notification as read
  Future<void> markRead(String notifId) async {
    await _db.collection('Notifications').doc(notifId).update({'isRead': true});
  }
}

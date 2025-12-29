// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:procopy/features/notifications/notificationservice.dart';

// class CustomerNotificationsPage extends StatelessWidget {
//   final String customerId;
//   final NotificationService _service = NotificationService();

//   CustomerNotificationsPage({required this.customerId, super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Notifications'),
//         backgroundColor: const Color(0xFF006064),
//         actions: [
//           TextButton(
//             onPressed: () => _service.markAllReadForUser(customerId),
//             child: const Text(
//               'Mark All Read',
//               style: TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//       body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
//         stream: _service.notificationsStream(customerId),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final docs = snapshot.data!.docs;
//           if (docs.isEmpty) {
//             return const Center(child: Text('No notifications yet'));
//           }

//           return ListView.separated(
//             padding: const EdgeInsets.all(12),
//             itemCount: docs.length,
//             separatorBuilder: (_, __) => const SizedBox(height: 8),
//             itemBuilder: (context, index) {
//               final data = docs[index].data();
//               final read = data['isRead'] ?? false;
//               final timestamp = data['timestamp'] as Timestamp?;

//               return Card(
//                 color: read ? Colors.white : const Color(0xFFE0F7FA),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 elevation: 1,
//                 child: ListTile(
//                   leading: const Icon(Icons.notifications, color: Color(0xFF00838F)),
//                   title: Text(
//                     data['message'] ?? '',
//                     style: const TextStyle(fontWeight: FontWeight.w500),
//                   ),
//                   subtitle: Text(data['type'] ?? ''),
//                   trailing: Text(
//                     timestamp != null
//                         ? timestamp.toDate().toLocal().toString().split('.')[0]
//                         : '',
//                     style: const TextStyle(fontSize: 11, color: Colors.grey),
//                   ),
//                   onTap: () async {
//                     if (docs[index].id.isNotEmpty) {
//                       await _service.markRead(docs[index].id);
//                     }
//                   },
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationListenerWidget extends StatefulWidget {
  final String role; // Example: "agency"
  const NotificationListenerWidget({super.key, required this.role});

  @override
  State<NotificationListenerWidget> createState() =>
      _NotificationListenerWidgetState();
}

class _NotificationListenerWidgetState
    extends State<NotificationListenerWidget> {
  bool isPanelOpen = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Notifications')
          .where('role', isEqualTo: widget.role)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        final notifications = snapshot.data?.docs ?? [];
        final unreadCount =
            notifications.where((n) => !(n['isRead'] ?? false)).length;

        return Stack(
          children: [
            // 🔔 Floating Bell Icon
            Positioned(
              right: 16,
              bottom: 90,
              child: FloatingActionButton(
                heroTag: 'notifications_fab',
                backgroundColor: Colors.cyan[700],
                onPressed: () {
                  setState(() {
                    isPanelOpen = !isPanelOpen;
                  });
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.notifications, color: Colors.white),
                    if (unreadCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 🧾 Floating Notification Panel
            if (isPanelOpen)
              Positioned(
                right: 16,
                bottom: 160,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 300,
                    height: 350,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.cyan[700],
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Notifications',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close,
                                    color: Colors.white, size: 20),
                                onPressed: () =>
                                    setState(() => isPanelOpen = false),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: notifications.isEmpty
                              ? const Center(
                                  child: Text(
                                    "No notifications",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: notifications.length,
                                  itemBuilder: (context, index) {
                                    final n = notifications[index];
                                    final title = n['title'] ?? '';
                                    final msg = n['message'] ?? '';
                                    final isRead = n['isRead'] ?? false;
                                    return ListTile(
                                      title: Text(
                                        title,
                                        style: TextStyle(
                                          fontWeight: isRead
                                              ? FontWeight.normal
                                              : FontWeight.bold,
                                          color: Colors.cyan[700],
                                        ),
                                      ),
                                      subtitle: Text(
                                        msg,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      onTap: () {
                                        FirebaseFirestore.instance
                                            .collection('Notifications')
                                            .doc(n.id)
                                            .update({'isRead': true});
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

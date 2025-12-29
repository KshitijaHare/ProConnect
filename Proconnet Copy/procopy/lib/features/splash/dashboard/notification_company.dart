import 'package:flutter/material.dart';

class NotificationsCPage extends StatefulWidget {
  const NotificationsCPage({super.key});

  @override
  State<NotificationsCPage> createState() => _NotificationsPageCState();
}

class _NotificationsPageCState extends State<NotificationsCPage> {
  final List<Map<String, dynamic>> _notifications = [
    {
      "title": "New order received",
      "message": "You have a new order from client 'XYZ Ltd'.",
      "time": "2h ago",
      "icon": Icons.work_outline,
      "read": false,
    },
    {
      "title": "Payment Received",
      "message": "Client 'Acme Corp' has sent a payment of \$1200.",
      "time": "5h ago",
      "icon": Icons.monetization_on_outlined,
      "read": true,
    },
    {
      "title": "Meeting Reminder",
      "message": "Your strategy call is scheduled for 3:00 PM today.",
      "time": "1d ago",
      "icon": Icons.calendar_today_outlined,
      "read": false,
    },
    {
      "title": "Offer Expiring Soon",
      "message": "Your special offer ends tomorrow. Renew now!",
      "time": "2d ago",
      "icon": Icons.local_offer_outlined,
      "read": true,
    },
  ];

  void _clearAllNotifications() {
    setState(() {
      _notifications.clear();
    });
  }

  void _markAsRead(int index) {
    setState(() {
      _notifications[index]["read"] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: "Clear All",
            onPressed:
                _notifications.isEmpty
                    ? null
                    : () {
                      showDialog(
                        context: context,
                        builder:
                            (_) => AlertDialog(
                              title: const Text("Clear All Notifications?"),
                              content: const Text(
                                "This action cannot be undone.",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Cancel"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    _clearAllNotifications();
                                  },
                                  child: const Text(
                                    "Clear All",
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
      body:
          _notifications.isEmpty
              ? const Center(
                child: Text(
                  "No notifications yet ",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
              : ListView.builder(
                itemCount: _notifications.length,
                padding: const EdgeInsets.all(12),
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  final bool isRead = notification["read"];

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: isRead ? Colors.white : Colors.cyan.shade50,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.cyan.withOpacity(
                          isRead ? 0.1 : 0.25,
                        ),
                        child: Icon(notification["icon"], color: Colors.cyan),
                      ),
                      title: Text(
                        notification["title"],
                        style: TextStyle(
                          fontWeight:
                              isRead ? FontWeight.w500 : FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: Text(notification["message"]),
                      trailing: Text(
                        notification["time"],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      onTap: () {
                        _markAsRead(index);
                        void showNotificationDetails(
                          BuildContext context,
                          List<Map<String, dynamic>> notifications,
                        ) {
                          showBottomSheet(
                            context: context,
                            builder:
                                (_) => Container(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notification["title"],
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(notification["message"]),
                                      const SizedBox(height: 12),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: TextButton(
                                          onPressed:
                                              () => Navigator.pop(context),
                                          child: const Text("Close"),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          );
                        }

                        showNotificationDetails(context, _notifications);
                      },
                    ),
                  );
                },
              ),
    );
  }
}

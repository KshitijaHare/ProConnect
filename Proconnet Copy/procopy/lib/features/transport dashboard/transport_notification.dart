import 'package:flutter/material.dart';

class TransporterNotificationsPage extends StatelessWidget {
  final List<Map<String, String>> notifications = [
    {
      "source": "Company",
      "message": "New delivery task assigned for Diwali gift packs.",
      "time": "10 mins ago",
    },
    {
      "source": "Salesman",
      "message": "Order confirmed for incense sticks delivery to Pune.",
      "time": "20 mins ago",
    },
    {
      "source": "Agency",
      "message": "Pickup request for electronics shipment from Nagpur depot.",
      "time": "30 mins ago",
    },
    {
      "source": "Wholesaler",
      "message": "Goods ready for transfer to retailer in Solapur.",
      "time": "45 mins ago",
    },
    {
      "source": "Retailer",
      "message": "Please confirm expected delivery date for LED lights.",
      "time": "1 hr ago",
    },
    {
      "source": "Customer",
      "message": "Customer rated your last delivery 5⭐ — great job!",
      "time": "2 hrs ago",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan[600],
        title: const Text("Notifications"),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            color: Colors.cyan[50],
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
                child: Text(
                  notif["source"]![0],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                notif["source"]!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(notif["message"]!),
              trailing: Text(
                notif["time"]!,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          );
        },
      ),
    );
  }
}

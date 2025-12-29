import 'package:flutter/material.dart';

// 🔹 Model for Notifications
class NotificationModel {
  final String sender; // Company / Agency / Wholesaler / Customer
  final String title; // Notification Title
  final String description; // Notification Description
  final String? imageUrl; // Optional Product Image
  final String date; // Date / Time

  NotificationModel({
    required this.sender,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.date,
  });
}

class RetailerNotificationsPage extends StatelessWidget {
  const RetailerNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 🔹 Sample Notification Data — Only for Incense Sticks
    final List<NotificationModel> notifications = [
      NotificationModel(
        sender: "Company",
        title: "New Incense Stick Launched!",
        description:
            "Introducing our new Sandalwood Bliss incense sticks — premium fragrance for your customers.",
        imageUrl:
            "https://tse3.mm.bing.net/th/id/OIP.5fEC9FDWwMR96GRS5vxi0AHaJ4?w=800&h=1067&rs=1&pid=ImgDetMain&o=7&rm=3",
        date: "01 Nov 2025, 10:00 AM",
      ),
      NotificationModel(
        sender: "Wholesaler",
        title: "Order Update",
        description:
            "Your order #INC5673 for 'Lavender Fragrance Incense Sticks' has been shipped.",
        imageUrl:
            "https://th.bing.com/th/id/OIP.UdGn59AwuFtIojafBRERMAHaHa?w=205&h=205&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
        date: "01 Nov 2025, 9:30 AM",
      ),
      NotificationModel(
        sender: "Agency",
        title: "Payment Received",
        description:
            "₹3,200 payment for your last incense sticks order has been successfully received.",
        date: "31 Oct 2025, 6:45 PM",
      ),
      NotificationModel(
        sender: "Customer",
        title: "Customer Feedback",
        description:
            "Customer Priya: 'The new rose-scented incense sticks smell divine! Please restock soon.'",
        date: "31 Oct 2025, 3:15 PM",
      ),
      NotificationModel(
        sender: "Wholesaler",
        title: "Special Diwali Offer!",
        description:
            "Get 20% off on bulk purchase of 'Jasmine Aura' incense sticks this festive week.",
        imageUrl:
            "https://th.bing.com/th/id/OIP.NBHL66iPg1DSa9xiAHhw6QHaE7?w=236&h=150&c=6&o=7&dpr=1.3&pid=1.7&rm=3",
        date: "30 Oct 2025, 11:00 AM",
      ),
      NotificationModel(
        sender: "Company",
        title: "Restock Reminder",
        description:
            "Your inventory for 'Rose Heaven' incense sticks is running low. Restock now to avoid delay.",
        imageUrl:
            "https://tse2.mm.bing.net/th/id/OIP.arxfugpI5tSOwr-Yxn5UTgHaHa?rs=1&pid=ImgDetMain&o=7&rm=3",
        date: "29 Oct 2025, 5:00 PM",
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        title: const Text("Notifications"),
        centerTitle: true,
        elevation: 2,
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
      ),
      body: ListView.builder(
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
                  // 🔹 Product Image (if available)
                  if (notif.imageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        notif.imageUrl!,
                        height: 80,
                        width: 80,
                        fit: BoxFit.cover,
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
                        Icons.notifications,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),

                  const SizedBox(width: 12),

                  // 🔹 Notification Text Info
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
                            notif.date,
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

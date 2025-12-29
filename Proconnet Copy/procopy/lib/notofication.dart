import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with SingleTickerProviderStateMixin {
  final CollectionReference notificationsRef = FirebaseFirestore.instance
      .collection('AddProductsNotifications');

  final Set<String> expandedNotifications = {};
  final Set<String> handledProductIds = {}; // ✅ avoid duplicates
  late AnimationController _controller;

  String timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 1) return '${diff.inDays}d ago';
    if (diff.inHours > 1) return '${diff.inHours}h ago';
    if (diff.inMinutes > 1) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  Future<void> markAsRead(String id) async {
    await notificationsRef.doc(id).update({'read': true});
  }

  Future<void> clearAll() async {
    final snapshot = await notificationsRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
    handledProductIds.clear(); // also clear memory cache
  }

  /// ✅ Listen for new product additions and add notifications automatically
  void _listenToProductAdditions() {
    FirebaseFirestore.instance.collection('Products').snapshots().listen((
      snapshot,
    ) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data == null) continue;

          final productId = change.doc.id;

          // ✅ Skip if already processed
          if (handledProductIds.contains(productId)) continue;
          handledProductIds.add(productId);

          final String title = data['title'] ?? 'New Order';
          final String image = data['image'] ?? '';

          notificationsRef.add({
            'title': 'New Order Added',
            'message': '$title has been added successfully.',
            'image': image,
            'timestamp': FieldValue.serverTimestamp(),
            'read': false,
            'productId': productId,
          });
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _listenToProductAdditions();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // 🌈 Gradient Background Decoration
  BoxDecoration _buildGradientBackground() {
    return const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2), Color(0xFF80DEEA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }

  // 🧊 Notification Card
  Widget _buildNotificationCard(
    Map<String, dynamic> data,
    String docId,
    bool isExpanded,
    bool isRead,
    DateTime time,
    int index,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _controller,
        curve: Interval((index / 10), 1.0, curve: Curves.easeOut),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval((index / 10), 1.0, curve: Curves.easeOut),
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isRead ? Colors.white.withOpacity(0.9) : Colors.cyan.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRead ? Colors.grey.shade300 : const Color(0xFF00838F),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(2, 4),
              ),
            ],
          ),
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              await markAsRead(docId);
              setState(() {
                if (isExpanded) {
                  expandedNotifications.remove(docId);
                } else {
                  expandedNotifications.add(docId);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child:
                            data['image'] != null &&
                                    data['image'].toString().isNotEmpty
                                ? Image.network(
                                  data['image'],
                                  width: 55,
                                  height: 55,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, __, ___) => const Icon(
                                        Icons.image_not_supported,
                                        color: const Color(0xFF00838F),
                                        size: 40,
                                      ),
                                )
                                : const Icon(
                                  Icons.notifications_active_outlined,
                                  color: const Color(0xFF00838F),
                                  size: 40,
                                ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['title'] ?? '',
                              style: TextStyle(
                                fontWeight:
                                    isRead ? FontWeight.w500 : FontWeight.bold,
                                color: Colors.black87,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              timeAgo(time),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: Colors.cyan.shade600,
                      ),
                    ],
                  ),
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(color: Colors.cyanAccent),
                          Text(
                            data['message'] ?? '',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                    crossFadeState:
                        isExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🧠 Main UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: _buildGradientBackground(),
        child: Column(
          children: [
            // 🌤️ Header
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.only(top: 50, bottom: 20),
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Text(
                      "🔔 Notifications",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_forever_rounded,
                      color: Colors.white,
                    ),
                    tooltip: "Clear All",
                    onPressed: () async {
                      await clearAll();
                    },
                  ),
                ],
              ),
            ),

            // 📜 Notifications List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    notificationsRef
                        .orderBy('timestamp', descending: true)
                        .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Colors.cyanAccent,
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.inbox_rounded,
                            size: 80,
                            color: const Color(0xFF00838F),
                          ),
                          SizedBox(height: 10),
                          Text(
                            "No notifications yet",
                            style: TextStyle(
                              fontSize: 17,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final notifications = snapshot.data!.docs;
                  _controller.forward(from: 0);

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final doc = notifications[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final bool isRead = data['read'] ?? false;
                      final DateTime time =
                          (data['timestamp'] as Timestamp?)?.toDate() ??
                          DateTime.now();
                      final bool isExpanded = expandedNotifications.contains(
                        doc.id,
                      );

                      return _buildNotificationCard(
                        data,
                        doc.id,
                        isExpanded,
                        isRead,
                        time,
                        index,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrdersAPage extends StatefulWidget {
  const OrdersAPage({super.key});

  @override
  State<OrdersAPage> createState() => _OrdersAPageState();
}

class _OrdersAPageState extends State<OrdersAPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> wholesalerOrders = [];
  List<Map<String, dynamic>> retailerOrders = [];
  bool loading = true;
  String searchQuery = "";
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    fetchOrders();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// ✅ Fetch both Wholesaler and Retailer orders
  Future<void> fetchOrders() async {
    setState(() => loading = true);
    try {
      final wholesalerSnap =
          await FirebaseFirestore.instance
              .collection("wholesaler_orders")
              .orderBy("timestamp", descending: true)
              .get();

      final retailerSnap =
          await FirebaseFirestore.instance
              .collection("retailer_orders")
              .orderBy("timestamp", descending: true)
              .get();

      wholesalerOrders =
          wholesalerSnap.docs.map((doc) {
            final data = doc.data();
            return {
              'orderId': data['orderId'] ?? doc.id,
              'timestamp': data['timestamp'],
              'totalAmount': data['totalAmount'] ?? 0.0,
              'items': List<Map<String, dynamic>>.from(data['items'] ?? []),
            };
          }).toList();

      retailerOrders =
          retailerSnap.docs.map((doc) {
            final data = doc.data();
            final rawItems = data['items'] ?? [];

            // 🔹 Normalize the item list
            final List<Map<String, dynamic>> normalizedItems =
                List<Map<String, dynamic>>.from(
                  rawItems.map((item) {
                    return {
                      'title':
                          item['title'] ??
                          item['Product name'] ??
                          item['productName'] ??
                          'Unnamed Product',
                      'quantity': item['quantity'] ?? item['qty'] ?? 1,
                      'price':
                          item['price'] ??
                          item['unitPrice'] ??
                          item['amount'] ??
                          item['totalPrice'] ??
                          0,
                    };
                  }),
                );

            return {
              'orderId': data['orderId'] ?? doc.id,
              'timestamp': data['timestamp'],
              'totalAmount': data['totalAmount'] ?? 0.0,
              'items': normalizedItems,
            };
          }).toList();

      log(
        "✅ Loaded ${wholesalerOrders.length} wholesaler and ${retailerOrders.length} retailer orders",
      );
      // restart animation
      _controller.forward(from: 0);
    } catch (e) {
      log("❌ Error fetching orders: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error loading orders: $e")));
      }
    }
    if (mounted) setState(() => loading = false);
  }

  /// 🔍 Filter orders based on search text
  List<Map<String, dynamic>> _filterOrders(List<Map<String, dynamic>> orders) {
    if (searchQuery.trim().isEmpty) return orders;
    final q = searchQuery.toLowerCase();
    return orders.where((order) {
      final products = (order['items'] as List)
          .map((item) => item['title'].toString().toLowerCase())
          .join(", ");
      final id = order['orderId'].toString().toLowerCase();
      final amount = order['totalAmount'].toString().toLowerCase();
      return products.contains(q) || id.contains(q) || amount.contains(q);
    }).toList();
  }

  /// 🧾 Order Card (animated)
  Widget _buildOrderCard(Map<String, dynamic> order, int index, Color accent) {
    final items = (order['items'] as List).cast<Map<String, dynamic>>();
    final formattedDate =
        order['timestamp'] != null
            ? DateFormat(
              'dd MMM yyyy, hh:mm a',
            ).format((order['timestamp'] as Timestamp).toDate())
            : "Unknown";

    // compute a short products summary
    final productSummary = items.take(3).map((i) => i['title']).join(" · ");

    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _controller,
        curve: Interval(
          (index * 0.05).clamp(0.0, 0.9),
          1.0,
          curve: Curves.easeOut,
        ),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.10),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              (index * 0.05).clamp(0.0, 0.9),
              1.0,
              curve: Curves.easeOutQuart,
            ),
          ),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              collapsedBackgroundColor: Colors.white,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // left accent circle with initials
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          accent.withOpacity(0.2),
                          accent.withOpacity(0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: accent,
                        child: Text(
                          order['orderId']
                              .toString()
                              .replaceAll('#', '')
                              .substring(0, 1)
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Order #${order['orderId']}",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.grey[900],
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          productSummary.isNotEmpty
                              ? productSummary
                              : "No items",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "₹${order['totalAmount'].toString()}",
                          style: TextStyle(
                            color: accent.darken(0.05),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formattedDate,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: const Icon(Icons.keyboard_arrow_down_rounded),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    children:
                        items.map((i) {
                          final title = i['title'] ?? 'Unnamed Product';
                          final qty = i['quantity'] ?? 1;
                          final price = i['price'] ?? 0;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: accent.withOpacity(0.06),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withOpacity(0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // thumbnail circle (first letter)
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: accent.withOpacity(0.12),
                                  child: Text(
                                    (title as String).isNotEmpty
                                        ? title[0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      color: accent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Qty: $qty",
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  "₹${price.toString()}",
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🧩 Section Builder
  Widget _buildSection(
    String title,
    List<Map<String, dynamic>> orders,
    Color accent,
  ) {
    final filtered = _filterOrders(orders);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 26,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    color: accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (filtered.isNotEmpty)
                  Text(
                    "${filtered.length} items",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
              ],
            ),
          ),

          // Orders List
          filtered.isEmpty
              ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_rounded,
                        size: 48,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "No $title found",
                        style: TextStyle(color: Colors.black54, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              )
              : ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: filtered.length,
                itemBuilder:
                    (context, index) =>
                        _buildOrderCard(filtered[index], index, accent),
              ),
        ],
      ),
    );
  }

  /// 🧠 UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // bright gradient appBar using PreferredSize
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(92),
        child: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00BCD4), Color(0xFF00838F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          centerTitle: true,
          elevation: 0,
          title: const Text(
            "All Orders",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh),
              onPressed: fetchOrders,
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: _buildSearchBar(),
            ),
          ),
        ),
      ),
      backgroundColor: Colors.grey[50],
      body:
          loading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00838F)),
              )
              : RefreshIndicator(
                color: const Color(0xFF00838F),
                onRefresh: fetchOrders,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      // 🟩 Wholesaler Orders
                      _buildSection(
                        "Wholesaler Orders",
                        wholesalerOrders,
                        const Color(0xFF00838F),
                      ),
                      const SizedBox(height: 8),
                      // 🟦 Retailer Orders
                      _buildSection(
                        "Retailer Orders",
                        retailerOrders,
                        Colors.orangeAccent,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
    );
  }

  /// 🔎 Search bar widget with clear button
  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Icon(Icons.search, color: Color(0xFF00838F)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: "Search by product, id or amount...",
                hintStyle: TextStyle(color: Colors.grey[500]),
                border: InputBorder.none,
                isCollapsed: true,
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
          ),
          if (searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => searchQuery = ""),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(Icons.close, color: Colors.grey[500]),
              ),
            ),
        ],
      ),
    );
  }
}

/// small Color helper to darken a color slightly
extension ColorUtils on Color {
  Color darken([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final f = 1 - amount;
    return Color.fromARGB(
      alpha,
      (red * f).round(),
      (green * f).round(),
      (blue * f).round(),
    );
  }
}

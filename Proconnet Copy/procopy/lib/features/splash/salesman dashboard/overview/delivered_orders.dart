import 'package:flutter/material.dart';
import 'dart:math';

// --- THEME CONSTANTS ---
const Color kDarkCyan = Color(0xFF008080);
const Color kDeliveredGreen = Color(
  0xFF388E3C,
); // Dark Green for Delivered status
const Color kPaidGreen = Color(0xFF66BB6A); // Light Green for Paid status
const Color kPendingRed = Color(0xFFE53935); // Red for Pending status
const Color kAccentColor = Color(0xFF004d4d);
// -----------------------

enum OrderCategory { all, box, pouch, zipper, dhoop }

class DeliveredOrdersScreen extends StatefulWidget {
  const DeliveredOrdersScreen({super.key});

  @override
  State<DeliveredOrdersScreen> createState() => _DeliveredOrdersScreenState();
}

class _DeliveredOrdersScreenState extends State<DeliveredOrdersScreen> {
  List<Order> orders = [];
  List<Order> filteredOrders = [];
  String sortOption = 'Date';
  OrderCategory selectedCategory = OrderCategory.all;
  final Random _random = Random();

  /// 🏷 Product names by category
  final Map<OrderCategory, List<String>> categoryProductNames = {
    OrderCategory.box: [
      'Mono Carton Box',
      'Rigid Box',
      'Window Display Box',
      'Corrugated Box',
      'Custom Printed Box',
      'Drawer Style Box',
    ],
    OrderCategory.pouch: [
      'Center Seal Pouch',
      'Gusseted Pouch',
      'Spout Pouch',
      'Flat Bottom Pouch',
      'Stand-up Pouch',
      'Three Side Seal Pouch',
    ],
    OrderCategory.zipper: [
      'Kraft Paper Zipper Bag',
      'Metallic Foil Zipper Pouch',
      'Transparent Window Zipper Pouch',
      'Matte Finish Zipper Bag',
      'Reusable Ziplock Pouch',
      'Glossy Zipper Pouch',
    ],
    OrderCategory.dhoop: [
      'Sandalwood Dhoop',
      'Mogra Dhoop Cones',
      'Kesar Chandan Dhoop',
      'Loban Herbal Dhoop',
      'Rose Fragrance Dhoop',
      'Jasmine Dhoop Cones',
    ],
  };

  @override
  void initState() {
    super.initState();
    orders = _generateOrders();
    _applyFilters();
  }

  /// Generate random delivered orders
  List<Order> _generateOrders() {
    List<OrderCategory> categories = [
      OrderCategory.box,
      OrderCategory.pouch,
      OrderCategory.zipper,
      OrderCategory.dhoop,
    ];

    return List.generate(30, (index) {
      final category = categories[index % categories.length];
      final productList = categoryProductNames[category]!;
      final productName = productList[_random.nextInt(productList.length)];

      return Order(
        productName: productName,
        customer: 'Customer ${index + 1}',
        status: 'Delivered',
        date: DateTime.now().subtract(Duration(days: index)),
        category: category,
        paymentStatus: (index % 2 == 0) ? "Paid" : "Pending",
        address: 'Plot No. ${index + 10}, Industrial Zone ${index % 4 + 1}',
        isFavorite: _random.nextBool(), // Random favorite status
      );
    });
  }

  void _filterByCategory(OrderCategory category) {
    setState(() => selectedCategory = category);
    _applyFilters();
  }

  void _applyFilters() {
    List<Order> temp = List.from(orders);

    if (selectedCategory != OrderCategory.all) {
      temp = temp.where((order) => order.category == selectedCategory).toList();
    }

    temp.sort((a, b) {
      if (sortOption == 'Date') return b.date.compareTo(a.date);
      if (sortOption == 'Customer') return a.customer.compareTo(b.customer);
      return 0;
    });

    setState(() => filteredOrders = temp);
  }

  void _changeSort(String? option) {
    if (option != null) {
      setState(() => sortOption = option);
      _applyFilters();
    }
  }

  Future<void> _refreshOrders() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      orders.shuffle();
      _applyFilters();
    });
  }

  // Helper to get category icon
  IconData _getCategoryIcon(OrderCategory category) {
    switch (category) {
      case OrderCategory.box:
        return Icons.inventory_2_outlined;
      case OrderCategory.pouch:
        return Icons.shopping_bag_outlined;
      case OrderCategory.zipper:
        return Icons.lock_outline;
      case OrderCategory.dhoop:
        return Icons.local_fire_department_outlined;
      case OrderCategory.all:
        return Icons.list_alt;
    }
  }

  // Enhanced Category Button UI
  Widget _buildCategoryButton(OrderCategory category, String label) {
    final bool isSelected = category == selectedCategory;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        avatar: Icon(
          _getCategoryIcon(category),
          size: 18,
          color: isSelected ? Colors.white : kDarkCyan,
        ),
        selected: isSelected,
        selectedColor: kDarkCyan,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : kDarkCyan,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        side: const BorderSide(color: kDarkCyan, width: 1.5),
        onSelected: (selected) {
          if (selected) _filterByCategory(category);
        },
      ),
    );
  }

  void _navigateToOrderDetails(Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- GRADIENT BACKGROUND ---
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kAccentColor, kDarkCyan],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // --- THEMED APP BAR ---
            PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: AppBar(
                title: const Text(
                  'Delivered Orders',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                iconTheme: const IconThemeData(color: Colors.white),
                actions: [
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sort, color: Colors.white),
                    onSelected: _changeSort,
                    itemBuilder:
                        (context) => const [
                          PopupMenuItem(
                            value: 'Date',
                            child: Text('Sort by Date'),
                          ),
                          PopupMenuItem(
                            value: 'Customer',
                            child: Text('Sort by Customer'),
                          ),
                        ],
                  ),
                ],
              ),
            ),
            // -------------------------

            // --- CATEGORY CHIPS ---
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Row(
                children: [
                  _buildCategoryButton(OrderCategory.all, 'All'),
                  _buildCategoryButton(OrderCategory.box, 'Box Packing'),
                  _buildCategoryButton(OrderCategory.pouch, 'Pouch Packing'),
                  _buildCategoryButton(OrderCategory.zipper, 'Zipper Pouch'),
                  _buildCategoryButton(OrderCategory.dhoop, 'Dhoop Stick'),
                ],
              ),
            ),
            // ----------------------

            // --- ORDER LIST ---
            Expanded(
              child: RefreshIndicator(
                key: ValueKey(selectedCategory.index),
                onRefresh: _refreshOrders,
                color: kDeliveredGreen,
                child:
                    filteredOrders.isEmpty
                        ? const Center(
                          child: Text(
                            'No delivered orders found.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        )
                        : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            return AnimatedOrderTile(
                              order: filteredOrders[index],
                              index: index,
                              getCategoryIcon: _getCategoryIcon,
                              onTap: _navigateToOrderDetails,
                            );
                          },
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🌟 DYNAMIC WIDGET FOR ANIMATION 🌟
class AnimatedOrderTile extends StatefulWidget {
  final Order order;
  final int index;
  final IconData Function(OrderCategory) getCategoryIcon;
  final void Function(Order) onTap;

  const AnimatedOrderTile({
    super.key,
    required this.order,
    required this.index,
    required this.getCategoryIcon,
    required this.onTap,
  });

  @override
  State<AnimatedOrderTile> createState() => _AnimatedOrderTileState();
}

class _AnimatedOrderTileState extends State<AnimatedOrderTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Apply staggered start based on index
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(
          (widget.index * 0.1).clamp(0.0, 1.0),
          1.0,
          curve: Curves.easeOut,
        ),
      ),
    );

    // Start the animation only when the widget is created
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Helper to get status color
  Color _getStatusColor(String status) {
    if (status == 'Delivered') return kDeliveredGreen;
    if (status == 'Paid') return kPaidGreen;
    if (status == 'Pending') return kPendingRed;
    return Colors.grey.shade700;
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return FadeTransition(
      opacity: _animation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: kDarkCyan.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => widget.onTap(order),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  // Image/Icon Placeholder
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: kDarkCyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      widget.getCategoryIcon(order.category),
                      color: kDarkCyan,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Order Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.productName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: kDarkCyan,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${order.customer}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Status, Date, and Favorite Icon
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: _getStatusColor(order.status),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            order.status,
                            style: TextStyle(
                              color: _getStatusColor(order.status),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.date.toLocal().toString().split(' ')[0],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      // Favorite Icon (Dynamic)
                      if (order.isFavorite)
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Details Screen
class OrderDetailsScreen extends StatelessWidget {
  final Order order;

  const OrderDetailsScreen({Key? key, required this.order}) : super(key: key);

  // Helper to get category icon
  IconData _getCategoryIcon(OrderCategory category) {
    switch (category) {
      case OrderCategory.box:
        return Icons.inventory_2_outlined;
      case OrderCategory.pouch:
        return Icons.shopping_bag_outlined;
      case OrderCategory.zipper:
        return Icons.lock_outline;
      case OrderCategory.dhoop:
        return Icons.local_fire_department_outlined;
      case OrderCategory.all:
        return Icons.list_alt;
    }
  }

  // Helper to get payment status color
  Color _getPaymentColor(String status) {
    if (status == 'Paid') return kPaidGreen;
    return kPendingRed;
  }

  // Enhanced Detail Tile Widget
  Widget _buildDetailTile(
    String title,
    String subtitle, {
    IconData? icon,
    Color? subtitleColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: icon != null ? Icon(icon, color: kDarkCyan, size: 28) : null,
        title: Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: subtitleColor ?? Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deliveryDateString = order.date.toLocal().toString().split(' ')[0];
    final expectedDeliveryDate = order.date.add(const Duration(days: 2));
    final expectedDateString =
        expectedDeliveryDate.toLocal().toString().split(' ')[0];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order Details',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [kDarkCyan, kAccentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Header Card with Icon and Status
            Card(
              color: kDeliveredGreen,
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getCategoryIcon(order.category),
                          color: Colors.white,
                          size: 40,
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            order.productName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (order.isFavorite)
                          const Icon(Icons.star, color: Colors.amber, size: 24),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Detail Tiles
            _buildDetailTile(
              'Customer Name',
              order.customer,
              icon: Icons.person_outline,
            ),
            _buildDetailTile(
              'Delivery Address',
              order.address,
              icon: Icons.location_on_outlined,
            ),
            _buildDetailTile(
              'Order Date',
              deliveryDateString,
              icon: Icons.calendar_today_outlined,
            ),
            _buildDetailTile(
              'Payment Status',
              order.paymentStatus,
              icon: Icons.credit_card,
              subtitleColor: _getPaymentColor(order.paymentStatus),
            ),
            _buildDetailTile(
              'Delivered On (Approx)',
              expectedDateString, // Re-using expected delivery date as placeholder for actual delivery date
              icon: Icons.local_shipping_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

/// Model class for an Order
class Order {
  final String productName;
  final String customer;
  final String status;
  final DateTime date;
  final OrderCategory category;
  final String paymentStatus;
  final String address;
  bool isFavorite;

  Order({
    required this.productName,
    required this.customer,
    required this.status,
    required this.date,
    required this.category,
    required this.paymentStatus,
    required this.address,
    this.isFavorite = false,
  });
}

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';
// import 'package:procopy/chatbot.dart';
// import 'package:procopy/features/orders/orders_screen.dart';
// import 'package:procopy/features/splash/dashboard/notification_company.dart';
// import 'package:procopy/features/splash/orders/orders_screen_forcompany.dart';
// import 'package:procopy/features/splash/profile/profile_s_screen.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/catogires/boxp.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/catogires/dhoopstickp.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/catogires/pouchp.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/catogires/zipperp.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/overview/total_products.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/salesmen_task_page.dart';
// import 'package:procopy/features/splash/supplay_chain.dart';
// import 'package:procopy/forumdemo.dart';
// import 'package:procopy/notofication.dart';
// import 'package:procopy/setteing.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:carousel_slider/carousel_slider.dart';

// import 'add_product_screen.dart';
// import 'add_salesman_screen.dart';
// import 'reports_screen.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/overview/active_salesmen.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/overview/delivered_orders.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/overview/pending_orders.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/setting.dart';
// import 'package:procopy/features/splash/salesman%20dashboard/notification_company.dart';

// // ✅ Dialog to choose between Add Product / Salesman
// void showAddChoiceDialog(BuildContext context) async {
//   final choice = await showDialog<String>(
//     context: context,
//     builder:
//         (context) => AlertDialog(
//           title: const Text('Add'),
//           content: const Text('What do you want to add?'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop('Product'),
//               child: const Text('Product'),
//             ),
//             TextButton(
//               onPressed: () => Navigator.of(context).pop('Salesman'),
//               child: const Text('Salesman'),
//             ),
//           ],
//         ),
//   );

//   if (choice == 'Product') {
//     Navigator.of(
//       context,
//       rootNavigator: true,
//     ).push(MaterialPageRoute(builder: (_) => const AddProductScreen()));
//   } else if (choice == 'Salesman') {
//     Navigator.of(
//       context,
//       rootNavigator: true,
//     ).push(MaterialPageRoute(builder: (_) => const SalesmenTaskPage()));
//   }
// }

// // 🧭 DashboardScreen
// class DashboardScreen extends StatefulWidget {
//   final String username;
//   final String role;

//   const DashboardScreen({
//     super.key,
//     required this.username,
//     required this.role,
//   });

//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen> {
//   int _currentIndex = 0;
//   String username = "";
//   String role = "";

//   final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
//     4,
//     (index) => GlobalKey<NavigatorState>(),
//   );

//   @override
//   void initState() {
//     super.initState();
//     _loadUserDetails();
//   }

//   Future<void> _loadUserDetails() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       username = prefs.getString('username') ?? widget.username;
//       role = prefs.getString('role') ?? widget.role;
//     });
//   }

//   Future<void> SideMenu(BuildContext context) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) => ProLoginPage()),
//       (route) => false,
//     );
//   }

//   List<Widget> get _pages => [
//     Navigator(
//       key: _navigatorKeys[0],
//       onGenerateRoute:
//           (settings) => MaterialPageRoute(
//             builder:
//                 (context) => DashboardTab(
//                   username: username,
//                   openAddDialog: () => showAddChoiceDialog(context),
//                 ),
//           ),
//     ),
//     Navigator(
//       key: _navigatorKeys[1],
//       onGenerateRoute:
//           (settings) => MaterialPageRoute(builder: (_) => const OrdersSalesScreen()),
//     ),
//     Navigator(
//       key: _navigatorKeys[2],
//       onGenerateRoute:
//           (settings) =>
//               MaterialPageRoute(builder: (_) => const ReportsScreen()),
//     ),
//     Navigator(
//       key: _navigatorKeys[3],
//       onGenerateRoute:
//           (settings) =>
//               MaterialPageRoute(builder: (_) => const SalesmenTaskPage()),
//     ),
//   ];

//   void _onTabTapped(int index) {
//     if (_currentIndex == index) {
//       _navigatorKeys[index].currentState!.popUntil((r) => r.isFirst);
//     } else {
//       setState(() => _currentIndex = index);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children:
//             _pages
//                 .asMap()
//                 .map((index, page) {
//                   return MapEntry(
//                     index,
//                     Offstage(offstage: _currentIndex != index, child: page),
//                   );
//                 })
//                 .values
//                 .toList(),
//       ),
//     );
//   }
// }

// // 🏠 Dashboard Tab
// class DashboardTab extends StatefulWidget {
//   final String username;
//   final VoidCallback openAddDialog;

//   const DashboardTab({
//     Key? key,
//     required this.username,
//     required this.openAddDialog,
//   }) : super(key: key);

//   @override
//   State<DashboardTab> createState() => _DashboardTabState();
// }

// class _DashboardTabState extends State<DashboardTab> {
//   List<OrderData> orders = [];

//   void _addOrder() {
//     final orderIdController = TextEditingController();
//     final customerNameController = TextEditingController();
//     final statusController = TextEditingController();

//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('Add New Order'),
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: orderIdController,
//                   decoration: const InputDecoration(labelText: 'Order ID'),
//                 ),
//                 TextField(
//                   controller: customerNameController,
//                   decoration: const InputDecoration(labelText: 'Customer Name'),
//                 ),
//                 TextField(
//                   controller: statusController,
//                   decoration: const InputDecoration(
//                     labelText: 'Status (Pending/Delivered)',
//                   ),
//                 ),
//               ],
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('Cancel'),
//               ),
//               ElevatedButton(
//                 onPressed: () {
//                   setState(() {
//                     orders.add(
//                       OrderData(
//                         orderId: orderIdController.text,
//                         customerName: customerNameController.text,
//                         status: statusController.text,
//                         date: DateTime.now(),
//                       ),
//                     );
//                   });
//                   Navigator.pop(context);
//                 },
//                 child: const Text('Add'),
//               ),
//             ],
//           ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Welcome ${widget.username}'),
//         backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
//         actions: [
//           // 🔴 Notification Icon with Real-time Badge
//           StreamBuilder<QuerySnapshot>(
//             stream:
//                 FirebaseFirestore.instance
//                     .collection('AddProductsNotifications')
//                     .where('read', isEqualTo: false)
//                     .snapshots(),
//             builder: (context, snapshot) {
//               int unreadCount =
//                   snapshot.hasData ? snapshot.data!.docs.length : 0;
//               return Stack(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.notifications_none,size: 25),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => const NotificationsPage(),
//                         ),
//                       );
//                     },
//                   ),
//                   if (unreadCount > 0)
//                     Positioned(
//                       right: 10,
//                       top: 10,
//                       child: Container(
//                         padding: const EdgeInsets.all(5),
//                         decoration: const BoxDecoration(
//                           color: Colors.red,
//                           shape: BoxShape.circle,
//                         ),
//                         child: Text(
//                           unreadCount.toString(),
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 8,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                 ],
//               );
//             },
//           ),

//           IconButton(
//             icon: const Icon(Icons.account_circle_outlined),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => const ProfileSScreen()),
//               );
//             },
//           ),
//           const SizedBox(width: 5),
//         ],
//       ),
//       drawer: _buildDrawer(context),

//       // 💬 Floating button for AI Chatbot
//       floatingActionButton: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: const LinearGradient(
//                 colors: [
//                   Color(0xFF8E2DE2),
//                   Color(0xFF4A00E0),
//                   Color(0xFF00E5FF),
//                 ],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.blueAccent.withOpacity(0.6),
//                   blurRadius: 12,
//                   spreadRadius: 1.5,
//                 ),
//               ],
//             ),
//             padding: const EdgeInsets.all(2.5),
//             child: FloatingActionButton(
//               heroTag: "chatbot_fab",
//               backgroundColor: Colors.black.withOpacity(0.15),
//               elevation: 0,
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => SupplyChainChatbotApp()),
//                 );
//               },
//               child: ClipOval(
//                 child: Lottie.asset(
//                   'assets/lottie/AI Robot.json',
//                   width: 56,
//                   height: 56,
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),

//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // 🖼️ Carousel Slider
//             CarouselSlider(
//               options: CarouselOptions(
//                 height: 180,
//                 autoPlay: true,
//                 enlargeCenterPage: true,
//                 viewportFraction: 0.9,
//                 aspectRatio: 16 / 9,
//                 autoPlayInterval: const Duration(seconds: 3),
//               ),
//               items:
//                   [
//                     'assets/amrutha.avif',
//                     'assets/amrutha2.avif',
//                     'assets/amrutha3.jpg',
//                   ].map((item) {
//                     return Builder(
//                       builder: (BuildContext context) {
//                         return Container(
//                           width: MediaQuery.of(context).size.width,
//                           margin: const EdgeInsets.symmetric(horizontal: 5.0),
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(12),
//                             image: DecorationImage(
//                               image: AssetImage(item),
//                               fit: BoxFit.cover,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.grey.withOpacity(0.4),
//                                 spreadRadius: 2,
//                                 blurRadius: 5,
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     );
//                   }).toList(),
//             ),
//             const SizedBox(height: 16),

//             const Text(
//               'Overview',
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 _buildOverviewCard(
//                   'Total Products',
//                   '120',
//                   Icons.inventory,
//                   const TotalProductsScreen(),
//                 ),
//                 _buildOverviewCard(
//                   'Pending Orders',
//                   '18',
//                   Icons.pending_actions,
//                   const PendingOrdersScreen(),
//                 ),
//                 _buildOverviewCard(
//                   'Delivered Orders',
//                   '95',
//                   Icons.delivery_dining,
//                   const DeliveredOrdersScreen(),
//                 ),
//                 _buildOverviewCard(
//                   'Tasks',
//                   '8',
//                   Icons.people,
//                   const SalesmenTaskPage(),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 14),
//             _buildEarningsCard(),
//             const SizedBox(height: 16),

//             const Text(
//               'Categories',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 children: [
//                   _buildCategoryButton(
//                     'Box Packing',
//                     const BoxPScreen(category: 'Box Packing'),
//                   ),
//                   _buildCategoryButton(
//                     'Pouch Packing',
//                     const PouchpScreen(category: 'Pouch Packing'),
//                   ),
//                   _buildCategoryButton(
//                     'Zipper Pouch',
//                     const ZipperpScreen(category: 'Zipper Pouch'),
//                   ),
//                   _buildCategoryButton(
//                     'Dhoop Sticks',
//                     const DhoopstickpScreen(category: 'Dhoop Sticks'),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),

//             const Text(
//               'Recent Orders',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             orders.isEmpty
//                 ? const Text('No orders added yet.')
//                 : ListView.separated(
//                   itemCount: orders.length,
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemBuilder: (context, index) {
//                     final order = orders[index];
//                     return ListTile(
//                       leading: Icon(
//                         Icons.inventory,
//                         color:
//                             order.status.toLowerCase() == 'delivered'
//                                 ? Colors.green
//                                 : Colors.orange,
//                       ),
//                       title: Text(order.orderId),
//                       subtitle: Text(
//                         'Customer: ${order.customerName}\nStatus: ${order.status}\nDate: ${order.date.toLocal().toString().split(' ')[0]}',
//                       ),
//                       trailing: const Icon(
//                         Icons.arrow_forward_ios,
//                         color: const Color(0xFF00838F).withOpacity(0.1),
//                       ),
//                       onTap:
//                           () => Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => const OrdersSalesScreen(),
//                             ),
//                           ),
//                     );
//                   },
//                   separatorBuilder: (context, index) => const Divider(),
//                 ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEarningsCard() {
//     double totalEarnings = 15250.75;
//     double totalCommission = 1850.50;
//     double pendingCommission = 300.00;

//     return Card(
//       color: Colors.cyan[50],
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 const Icon(
//                   Icons.account_balance_wallet,
//                   color: const Color(0xFF00838F).withOpacity(0.1),
//                   size: 32,
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   "Earnings Summary",
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Text(
//               "Total Earnings: ₹ ${totalEarnings.toStringAsFixed(2)}",
//               style: const TextStyle(fontSize: 16),
//             ),
//             Text(
//               "Total Commission: ₹ ${totalCommission.toStringAsFixed(2)}",
//               style: const TextStyle(fontSize: 15, color: Colors.green),
//             ),
//             Text(
//               "Pending Commission: ₹ ${pendingCommission.toStringAsFixed(2)}",
//               style: const TextStyle(fontSize: 15, color: Colors.orange),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildOverviewCard(
//     String title,
//     String value,
//     IconData icon,
//     Widget screen,
//   ) {
//     return Expanded(
//       child: GestureDetector(
//         onTap:
//             () => Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => screen),
//             ),
//         child: Card(
//           color: Colors.cyan[50],
//           child: Padding(
//             padding: const EdgeInsets.all(10),
//             child: Column(
//               children: [
//                 Icon(icon, color: const Color(0xFF00838F).withOpacity(0.1), size: 30),
//                 const SizedBox(height: 4),
//                 Text(
//                   title,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 Text(value, style: const TextStyle(fontSize: 16)),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCategoryButton(String label, Widget screen) {
//     return Padding(
//       padding: const EdgeInsets.only(right: 8),
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
//         onPressed:
//             () => Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => screen),
//             ),
//         child: Text(label),
//       ),
//     );
//   }

//   Drawer _buildDrawer(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         padding: EdgeInsets.zero,
//         children: [
//           UserAccountsDrawerHeader(
//             accountName: Text(widget.username),
//             accountEmail: const Text("salesman@company.com"),
//             currentAccountPicture: const CircleAvatar(
//               backgroundColor: Colors.white,
//               child: Icon(Icons.person, size: 45, color: Colors.cyan),
//             ),
//             decoration: BoxDecoration(color: Colors.cyan[400]),
//           ),
//           ListTile(
//             leading: const Icon(Icons.home_outlined),
//             title: const Text("Home"),
//             onTap: () => Navigator.pop(context),
//           ),
//           ListTile(
//             leading: const Icon(Icons.shopping_cart_outlined),
//             title: const Text("Orders"),
//             onTap:
//                 () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const OrdersSalesScreen()),
//                 ),
//           ),
//           ListTile(
//             leading: const Icon(Icons.add_box_outlined),
//             title: const Text("Products"),
//             onTap:
//                 () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => const TotalProductsScreen(),
//                   ),
//                 ),
//           ),
//           ListTile(
//             leading: const Icon(Icons.forum_outlined),
//             title: const Text("Forum"),
//             onTap:
//                 () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const ForumApp()),
//                 ),
//           ),
//           ListTile(
//             leading: const Icon(Icons.settings_outlined),
//             title: const Text("Settings"),
//             onTap:
//                 () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const SettingsPage()),
//                 ),
//           ),
//           const Divider(),
//           ListTile(
//             leading: const Icon(Icons.logout, color: Colors.red),
//             title: const Text("Logout"),
//             onTap:
//                 () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => ProLoginPage()),
//                 ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class OrderData {
//   final String orderId;
//   final String customerName;
//   final String status;
//   final DateTime date;

//   OrderData({
//     required this.orderId,
//     required this.customerName,
//     required this.status,
//     required this.date,
//   });
// }

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:procopy/chatbot.dart';
import 'package:procopy/features/notifications/salesman_notification.dart';
import 'package:procopy/features/orders/orders_screen.dart';
import 'package:procopy/features/splash/orders/orders_screen_forcompany.dart';
import 'package:procopy/features/splash/profile/profile_s_screen.dart';
import 'package:procopy/features/splash/salesman%20dashboard/catogires/boxp.dart';
import 'package:procopy/features/splash/salesman%20dashboard/catogires/dhoopstickp.dart';
import 'package:procopy/features/splash/salesman%20dashboard/catogires/pouchp.dart';
import 'package:procopy/features/splash/salesman%20dashboard/catogires/zipperp.dart';
import 'package:procopy/features/splash/salesman%20dashboard/overview/total_products.dart';
import 'package:procopy/features/splash/salesman%20dashboard/salesmen_task_page.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:procopy/forumdemo.dart';
import 'package:procopy/notofication.dart';
import 'package:procopy/setteing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:carousel_slider/carousel_slider.dart';

import 'add_product_screen.dart';
import 'add_salesman_screen.dart';
import 'reports_screen.dart';
import 'package:procopy/features/splash/salesman%20dashboard/overview/active_salesmen.dart';
import 'package:procopy/features/splash/salesman%20dashboard/overview/delivered_orders.dart';
import 'package:procopy/features/splash/salesman%20dashboard/overview/pending_orders.dart';
import 'package:procopy/features/splash/salesman%20dashboard/setting.dart';
import 'package:procopy/features/splash/salesman%20dashboard/notification_company.dart';

void showAddChoiceDialog(BuildContext context) async {
  final choice = await showDialog<String>(
    context: context,
    builder:
        (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Add',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text('What do you want to add?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('Product'),
              child: const Text(
                'Product',
                style: TextStyle(color: Color(0xFF00838F)),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('Salesman'),
              child: const Text(
                'Salesman',
                style: TextStyle(color: Color(0xFF00838F)),
              ),
            ),
          ],
        ),
  );

  if (choice == 'Product') {
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute(builder: (_) => const AddProductScreen()));
  } else if (choice == 'Salesman') {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => const SalesmenTaskPage(salesmanName: ''),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  final String username;
  final String role;

  const DashboardScreen({
    super.key,
    required this.username,
    required this.role,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  String username = "";
  String role = "";

  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (index) => GlobalKey<NavigatorState>(),
  );

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? widget.username;
      role = prefs.getString('role') ?? widget.role;
    });
  }

  Future<void> SideMenu(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ProLoginPage()),
      (route) => false,
    );
  }

  List<Widget> get _pages => [
    Navigator(
      key: _navigatorKeys[0],
      onGenerateRoute:
          (settings) => MaterialPageRoute(
            builder:
                (context) => DashboardTab(
                  username: username,
                  openAddDialog: () => showAddChoiceDialog(context),
                ),
          ),
    ),
    Navigator(
      key: _navigatorKeys[1],
      onGenerateRoute:
          (settings) =>
              MaterialPageRoute(builder: (_) => const OrdersSalesScreen()),
    ),
    Navigator(
      key: _navigatorKeys[2],
      onGenerateRoute:
          (settings) =>
              MaterialPageRoute(builder: (_) => const ReportsScreen()),
    ),
    Navigator(
      key: _navigatorKeys[3],
      onGenerateRoute:
          (settings) => MaterialPageRoute(
            builder: (_) => const SalesmenTaskPage(salesmanName: ''),
          ),
    ),
  ];

  void _onTabTapped(int index) {
    if (_currentIndex == index) {
      _navigatorKeys[index].currentState!.popUntil((r) => r.isFirst);
    } else {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children:
            _pages
                .asMap()
                .map((index, page) {
                  return MapEntry(
                    index,
                    Offstage(offstage: _currentIndex != index, child: page),
                  );
                })
                .values
                .toList(),
      ),
    );
  }
}

class DashboardTab extends StatefulWidget {
  final String username;
  final VoidCallback openAddDialog;

  const DashboardTab({
    Key? key,
    required this.username,
    required this.openAddDialog,
  }) : super(key: key);

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab>
    with TickerProviderStateMixin {
  List<OrderData> orders = [];
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _addOrder() {
    final orderIdController = TextEditingController();
    final customerNameController = TextEditingController();
    final statusController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Add New Order',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: orderIdController,
                  decoration: InputDecoration(
                    labelText: 'Order ID',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: customerNameController,
                  decoration: InputDecoration(
                    labelText: 'Customer Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: statusController,
                  decoration: InputDecoration(
                    labelText: 'Status (Pending/Delivered)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    orders.add(
                      OrderData(
                        orderId: orderIdController.text,
                        customerName: customerNameController.text,
                        status: statusController.text,
                        date: DateTime.now(),
                      ),
                    );
                  });
                  Navigator.pop(context);
                },
                child: const Text('Add', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF006064), Color(0xFF00838F), Color(0xFF0097A7)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: _buildBody(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      drawer: _buildDrawer(context),
      floatingActionButton: _buildFloatingButton(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          Builder(
            builder:
                (context) => GestureDetector(
                  onTap: () => Scaffold.of(context).openDrawer(),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.menu,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome Back👋',
                  style: TextStyle(
                    color: Color.fromARGB(199, 255, 255, 255),
                    fontSize: 20,
                  ),
                ),
                Text(
                  widget.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _buildIconButton(Icons.notifications_none, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SalesmanNotificationsPage(salesmanId: ''),
              ),
            );
          }),
          const SizedBox(width: 10),
          _buildIconButton(Icons.account_circle_outlined, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileSScreen()),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCarousel(),
          const SizedBox(height: 24),
          _buildSectionTitle('Overview'),
          const SizedBox(height: 12),
          _buildOverviewGrid(),
          const SizedBox(height: 24),
          _buildEarningsCard(),
          const SizedBox(height: 24),
          _buildSectionTitle('Categories'),
          const SizedBox(height: 12),
          _buildCategoriesRow(),
          const SizedBox(height: 24),
          _buildSectionTitle('Recent Orders'),
          const SizedBox(height: 12),
          _buildOrdersList(),
        ],
      ),
    );
  }

  Widget _buildCarousel() {
    return CarouselSlider(
      options: CarouselOptions(
        height: 180,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.9,
        aspectRatio: 16 / 9,
        autoPlayInterval: const Duration(seconds: 3),
      ),
      items:
          [
            'assets/amrutha.avif',
            'assets/amrutha2.avif',
            'assets/amrutha3.jpg',
          ].map((item) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  width: MediaQuery.of(context).size.width,
                  margin: const EdgeInsets.symmetric(horizontal: 5.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: DecorationImage(
                      image: AssetImage(item),
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00838F).withOpacity(0.3),
                        spreadRadius: 2,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                );
              },
            );
          }).toList(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00838F), Color(0xFF0097A7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263238),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewGrid() {
    final items = [
      {
        'title': 'Total Products',
        'value': '120',
        'icon': Icons.inventory_2_outlined,
        'screen': const TotalProductsScreen(),
      },
      {
        'title': 'Pending Orders',
        'value': '18',
        'icon': Icons.pending_actions_outlined,
        'screen': const PendingOrdersScreen(),
      },
      {
        'title': 'Delivered',
        'value': '95',
        'icon': Icons.check_circle_outline,
        'screen': const DeliveredOrdersScreen(),
      },
      {
        'title': 'Tasks',
        'value': '8',
        'icon': Icons.task_alt_outlined,
        'screen': const SalesmenTaskPage(salesmanName: ''),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 15,
        childAspectRatio: 1.0,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildOverviewCard(
          item['title'] as String,
          item['value'] as String,
          item['icon'] as IconData,
          item['screen'] as Widget,
        );
      },
    );
  }

  Widget _buildOverviewCard(
    String title,
    String value,
    IconData icon,
    Widget screen,
  ) {
    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          ),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00838F).withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00838F).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: const Color(0xFF00838F), size: 32),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00838F),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF37474F),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEarningsCard() {
    double totalEarnings = 15250.75;
    double totalCommission = 1850.50;
    double pendingCommission = 300.00;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF006064), Color(0xFF00838F), Color(0xFF00ACC1)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00838F).withOpacity(0.4),
            spreadRadius: 2,
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  "Earnings Summary",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildEarningRow(
              "Total Earnings",
              totalEarnings,
              Icons.trending_up,
            ),
            const SizedBox(height: 12),
            _buildEarningRow(
              "Commission",
              totalCommission,
              Icons.star_outline,
              isCommission: true,
            ),
            const SizedBox(height: 12),
            _buildEarningRow(
              "Pending",
              pendingCommission,
              Icons.schedule,
              isPending: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningRow(
    String label,
    double amount,
    IconData icon, {
    bool isCommission = false,
    bool isPending = false,
  }) {
    Color color = Colors.white;
    if (isCommission) color = const Color(0xFF69F0AE);
    if (isPending) color = const Color(0xFFFFD54F);

    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          "$label:",
          style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9)),
        ),
        const Spacer(),
        Text(
          "₹ ${amount.toStringAsFixed(2)}",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesRow() {
    final categories = [
      {
        'label': 'Box Packing',
        'screen': const BoxPScreen(category: 'Box Packing'),
      },
      {
        'label': 'Pouch Packing',
        'screen': const PouchpScreen(category: 'Pouch Packing'),
      },
      {
        'label': 'Zipper Pouch',
        'screen': const ZipperpScreen(category: 'Zipper Pouch'),
      },
      {
        'label': 'Dhoop Sticks',
        'screen': const DhoopstickpScreen(category: 'Dhoop Sticks'),
      },
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            categories.map((cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _buildCategoryButton(
                  cat['label'] as String,
                  cat['screen'] as Widget,
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildCategoryButton(String label, Widget screen) {
    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00838F), Color(0xFF00ACC1)],
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00838F).withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersList() {
    if (orders.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.inbox_outlined, size: 60, color: Colors.grey),
              SizedBox(height: 12),
              Text(
                'No orders added yet.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: orders.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final order = orders[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFB2EBF2), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color:
                    order.status.toLowerCase() == 'delivered'
                        ? const Color(0xFF69F0AE).withOpacity(0.2)
                        : const Color(0xFFFFD54F).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                color:
                    order.status.toLowerCase() == 'delivered'
                        ? const Color(0xFF00C853)
                        : const Color(0xFFFF6F00),
                size: 24,
              ),
            ),
            title: Text(
              order.orderId,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Customer: ${order.customerName}\nStatus: ${order.status}\nDate: ${order.date.toLocal().toString().split(' ')[0]}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF00838F),
              size: 18,
            ),
            onTap:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrdersSalesScreen()),
                ),
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
    );
  }

  Widget _buildFloatingButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0), Color(0xFF00E5FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.blueAccent.withOpacity(0.6),
                blurRadius: 12,
                spreadRadius: 1.5,
              ),
            ],
          ),
          padding: const EdgeInsets.all(2.5),
          child: FloatingActionButton(
            heroTag: "chatbot_fab",
            backgroundColor: Colors.black.withOpacity(0.15),
            elevation: 0,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SupplyChainChatbotApp()),
              );
            },
            child: ClipOval(
              child: Lottie.asset(
                'assets/lottie/AI Robot.json',
                width: 56,
                height: 56,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF006064), Color(0xFF00838F)],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF004D40), Color(0xFF00695C)],
                ),
              ),
              accountName: Text(
                widget.username,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              accountEmail: const Text("salesman@company.com"),
              currentAccountPicture: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  color: Colors.white,
                ),
                child: const Icon(
                  Icons.person,
                  size: 45,
                  color: Color(0xFF00838F),
                ),
              ),
            ),
            _buildDrawerItem(
              Icons.home_outlined,
              "Home",
              () => Navigator.pop(context),
            ),
            _buildDrawerItem(Icons.shopping_cart_outlined, "Orders", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersSalesScreen()),
              );
            }),
            _buildDrawerItem(Icons.add_box_outlined, "Products", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TotalProductsScreen()),
              );
            }),
            _buildDrawerItem(Icons.forum_outlined, "Forum", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ForumApp()),
              );
            }),
            _buildDrawerItem(Icons.settings_outlined, "Settings", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            }),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(color: Colors.white30, thickness: 1),
            ),
            _buildDrawerItem(Icons.logout, "Logout", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProLoginPage()),
              );
            }, isLogout: true),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isLogout = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.1),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isLogout ? const Color(0xFFFF5252) : Colors.white,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout ? const Color(0xFFFF5252) : Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class OrderData {
  final String orderId;
  final String customerName;
  final String status;
  final DateTime date;

  OrderData({
    required this.orderId,
    required this.customerName,
    required this.status,
    required this.date,
  });
}

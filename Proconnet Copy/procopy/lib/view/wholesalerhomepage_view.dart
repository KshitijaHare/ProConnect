// import 'package:flutter/material.dart';
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:lottie/lottie.dart';
// import 'package:procopy/chatbot.dart';
// import 'package:procopy/features/customer%20dashboard/home_page_cust.dart';
// import 'package:procopy/features/splash/supplay_chain.dart';
// import 'package:procopy/forumdemo.dart';
// import 'package:procopy/view/Add_product_view.dart';
// import 'package:procopy/view/Offers_category.dart';
// import 'package:procopy/view/offer_view.dart';

// class WholesalerHomePage extends StatelessWidget {
//   final List<String> carouselImages = [
//     'assets/caroselImage1.png',
//     'assets/carosel image2.png',
//     'assets/carosel image3.png',
//     'assets/carosel Image 4.png'
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Theme(
//       data: ThemeData(
//         primaryColor: const Color(0xFF00838F).withOpacity(0.1),
//         scaffoldBackgroundColor: Colors.cyan.shade50,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
//           foregroundColor: Colors.white,
//           elevation: 0,
//         ),
//         colorScheme: ColorScheme.fromSwatch().copyWith(
//           primary: const Color(0xFF00838F).withOpacity(0.1),
//           secondary: Colors.cyanAccent,
//         ),
//       ),
//       child: Scaffold(
//         drawer: const WholesalerDrawer(),
//         appBar: const WholesalerAppBar(title: "Wholesaler Dashboard"),
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(12.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // ---- Stats Cards ----
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _buildStatCard("Orders Today", "120", Colors.cyan),
//                   _buildStatCard("Pending Shipments", "35", Colors.orange),
//                   _buildStatCard("Inventory Alerts", "8", Colors.red),
//                 ],
//               ),
//               const SizedBox(height: 16),

//               // ---- Carousel ----
//               CarouselSlider(
//                 options: CarouselOptions(
//                   height: 150,
//                   autoPlay: true,
//                   enlargeCenterPage: true,
//                 ),
//                 items: carouselImages.map((path) {
//                   return Builder(
//                     builder: (BuildContext context) {
//                       return Container(
//                         width: MediaQuery.of(context).size.width,
//                         margin: const EdgeInsets.symmetric(horizontal: 5),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(12),
//                           image: DecorationImage(
//                             image: AssetImage(path),
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 }).toList(),
//               ),
//               const SizedBox(height: 16),

//               // ---- Sales Report ----
//               Container(
//                 height: 150,
//                 decoration: BoxDecoration(
//                   color: Colors.cyan.shade200,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Sales Report",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.cyan.shade900,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       Expanded(
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           children: [
//                             _buildReportItem("Today", "₹12,500"),
//                             _buildReportItem("This Week", "₹85,000"),
//                             _buildReportItem("This Month", "₹3,50,000"),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               Wrap(
//                 spacing: 12,
//                 runSpacing: 12,
//                 children: [
//                   // _buildQuickAction(context, Icons.add_box, "Add Product",
//                   //     const ProductFormPage()),
//                   _buildQuickAction(context, Icons.local_offer, "Create Offer",
//                       OffersPageByCategory()),
//                 ],
//               ),
//               const SizedBox(height: 16),

//               Text(
//                 "Top Products",
//                 style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                       color: Colors.cyan.shade900,
//                       fontWeight: FontWeight.bold,
//                     ),
//               ),
//               const SizedBox(height: 8),

//               GridView.count(
//                 physics: const NeverScrollableScrollPhysics(),
//                 shrinkWrap: true,
//                 crossAxisCount: 2,
//                 mainAxisSpacing: 12,
//                 crossAxisSpacing: 12,
//                 children: [
//                   _buildProductCard(
//                       "SWEETS", 80, 400, 'assets/topProduct4.png'),
//                   _buildProductCard(
//                       "ELECTRONICS", 90, 350, 'assets/topProduct3.png'),
//                   _buildProductCard(
//                       "AGARBATTI", 85, 420, 'assets/topProduct2.png'),
//                   _buildProductCard(
//                       "PESTICIDES", 120, 250, 'assets/topProduct1.png'),
//                 ],
//               ),
//             ],
//           ),
//         ),
//          floatingActionButton: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: const LinearGradient(
//                   colors: [
//                     Color(0xFF8E2DE2),
//                     Color(0xFF4A00E0),
//                     Color(0xFF00E5FF),
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.blueAccent.withOpacity(0.6),
//                     blurRadius: 12,
//                     spreadRadius: 1.5,
//                   ),
//                 ],
//               ),
//               padding: const EdgeInsets.all(2.5),
//               child: FloatingActionButton(
//                 heroTag: "chatbot_fab",
//                 backgroundColor: Colors.black.withOpacity(0.15),
//                 elevation: 0,
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => SupplyChainChatbotApp(),
//                     ),
//                   );
//                 },
//                 child: ClipOval(
//                   child: Lottie.asset(
//                     'assets/lottie/AI Robot.json',
//                     width: 56,
//                     height: 56,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatCard(String title, String count, Color color) {
//     return Container(
//       width: 110,
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title,
//               style: TextStyle(color: color, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           Text(count,
//               style: TextStyle(
//                   color: color, fontSize: 22, fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuickAction(
//       BuildContext context, IconData icon, String label, Widget destinationPage) {
//     return InkWell(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => destinationPage),
//         );
//       },
//       borderRadius: BorderRadius.circular(12),
//       child: Container(
//         width: 120,
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         decoration: BoxDecoration(
//           color: Colors.cyan.shade100,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 28, color: Colors.cyan.shade900),
//             const SizedBox(height: 8),
//             Text(
//               label,
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.cyan.shade900, fontSize: 14),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildReportItem(String title, String value) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           value,
//           style: TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//             color: Colors.cyan.shade900,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           title,
//           style: TextStyle(color: Colors.cyan.shade700, fontSize: 14),
//         ),
//       ],
//     );
//   }

//   Widget _buildProductCard(
//       String name, double price, int stock, String assetPath) {
//     return Card(
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(10),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(12),
//                 child: Image.asset(
//                   assetPath,
//                   fit: BoxFit.cover,
//                   width: double.infinity,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               name,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 color: Colors.cyan.shade900,
//               ),
//               overflow: TextOverflow.ellipsis,
//             ),
//             const SizedBox(height: 4),
//             Text("₹${price.toStringAsFixed(2)}",
//                 style: const TextStyle(fontWeight: FontWeight.bold)),
//             Text("Stock: $stock",
//                 style: TextStyle(color: Colors.grey.shade600)),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ------------------- AppBar -------------------
// class WholesalerAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final String title;
//   const WholesalerAppBar({super.key, required this.title});

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       leading: Builder(
//         builder: (context) => IconButton(
//           icon: const Icon(Icons.menu), // Hamburger icon
//           onPressed: () {
//             Scaffold.of(context).openDrawer(); // Open Drawer
//           },
//         ),
//       ),
//       title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
//       centerTitle: true,
//       actions: [
//         IconButton(onPressed: () {}, icon: const Icon(Icons.notifications)),
//         const Padding(
//           padding: EdgeInsets.only(right: 12),
//           child: CircleAvatar(child: Icon(Icons.person)),
//         ),
//       ],
//     );
//   }

//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);
// }

// // ------------------- Drawer -------------------
// class WholesalerDrawer extends StatelessWidget {
//   const WholesalerDrawer({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         padding: EdgeInsets.zero,
//         children: [
//           DrawerHeader(
//             decoration: const BoxDecoration(color: Colors.cyan),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const CircleAvatar(
//                   radius: 30,
//                   backgroundColor: Colors.white,
//                   child: Icon(Icons.store, color: const Color(0xFF00838F).withOpacity(0.1), size: 32),
//                 ),
//                 const SizedBox(height: 10),
//                 const Text("Wholesaler Name",
//                     style: TextStyle(color: Colors.white, fontSize: 18)),
//                 const Text("wholesaler@email.com",
//                     style: TextStyle(color: Colors.white70, fontSize: 14)),
//               ],
//             ),
//           ),
//           _drawerItem(Icons.home, "Home", () {
//             Navigator.pop(context);
//             Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                     builder: (_) => WholesalerHomePage()));
//           }),
//           _drawerItem(Icons.inventory, "Products", () {
//             Navigator.pop(context);
//             Navigator.push(
//                 context, MaterialPageRoute(builder: (_) => HomeScreen()));
//           }),
//           _drawerItem(Icons.list_alt, "Orders", () {
//             Navigator.pop(context);
//             Navigator.push(
//                 context, MaterialPageRoute(builder: (_) => WholesalerOrderPage()));
//           }),
//           _drawerItem(Icons.local_offer, "Offers", () {
//             Navigator.pop(context);
//             Navigator.push(
//                 context, MaterialPageRoute(builder: (_) => OffersPageByCategory()));
//           }),
//           _drawerItem(Icons.forum, "Forum", () {
//             Navigator.pop(context);
//             Navigator.push(
//                 context, MaterialPageRoute(builder: (_) => ForumScreen()));
//           }),
//           const Divider(),
//           _drawerItem(Icons.settings, "Settings", () {}),
//           _drawerItem(Icons.logout, "Logout", () {
//             Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (_) => ProLoginPage()),
//                 (route) => false,
//               );
//           }),
//         ],
//       ),
//     );
//   }

//   Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
//     return ListTile(
//       leading: Icon(icon, color: Colors.cyan.shade700),
//       title: Text(title, style: TextStyle(color: Colors.cyan.shade900)),
//       onTap: onTap,
//     );
//   }
// }

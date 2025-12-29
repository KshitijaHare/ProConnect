import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:lottie/lottie.dart';
import 'package:procopy/chatbot.dart';
import 'package:procopy/features/retailer%20dashboard/add_products_w_r.dart';
import 'package:procopy/features/retailer%20dashboard/create_offer_w_r_.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:procopy/features/wholesaler%20dashboard/Wholesaler_stock.dart';
import 'package:procopy/features/wholesaler%20dashboard/profile_w.dart';
import 'package:procopy/features/wholesaler%20dashboard/settings_Wholesaler.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholesaler_buy_products.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholesaler_notification.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholesaler_offer.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholesaler_order.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholesaler_product.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholesaleraddproduct.dart';
import 'package:procopy/forumdemo.dart';
import 'package:procopy/setteing.dart';
import 'package:procopy/view/offer_view.dart';

class WholesalerWHomePage extends StatefulWidget {
  const WholesalerWHomePage({super.key});

  @override
  State<WholesalerWHomePage> createState() => _WholesalerWHomePageState();
}

class _WholesalerWHomePageState extends State<WholesalerWHomePage>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  int _currentIndex = 0;
  List wholedata = [];

  final List<Map<String, dynamic>> topProducts = [
    {
      'name': 'Sandalwood Incense Stick',
      'price': 120.0,
      'desc': 'Soothing natural sandalwood fragrance.',
      'image':
          'https://5.imimg.com/data5/IW/HB/XT/SELLER-58478977/sandalwood-incense-sticks-500x500.jpg',
    },
    {
      'name': 'Lavender Incense Stick',
      'price': 130.0,
      'desc': 'Relaxing lavender scent for peaceful moments.',
      'image':
          'https://cdn.shopify.com/s/files/1/0273/9912/7133/products/71d7S-d90sL._AC_SL1000_480x480.jpg?v=1693922440',
    },
    {
      'name': 'Rose Incense Stick',
      'price': 110.0,
      'desc': 'Fragrant rose aroma for a refreshing feel.',
      'image':
          'https://m.media-amazon.com/images/I/71k7t4uxdnL._AC_SL1500_.jpg',
    },
    {
      'name': 'Jasmine Incense Stick',
      'price': 150.0,
      'desc': 'Sweet jasmine scent for relaxation.',
      'image': 'https://m.media-amazon.com/images/I/71z6iR5sJiL._AC_SX679_.jpg',
    },
  ];

  final List<String> carouselImages = [
    'assets/caroselImage1.png',
    'assets/carosel image2.png',
    'assets/carosel image3.png',
    'assets/carosel Image 4.png',
  ];

  @override
  void initState() {
    super.initState();
    fetchData();

    // ✅ Animation setup
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  void fetchData() async {
    QuerySnapshot docSnapshot =
        await FirebaseFirestore.instance.collection("Salesman_product").get();
    log(docSnapshot.toString());
    wholedata = docSnapshot.docs;
    log("AgencyPData : $wholedata");
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // 🔹 Edit product dialog
  void _editProduct(int index) {
    final product = topProducts[index];
    final nameController = TextEditingController(text: product['name']);
    final priceController = TextEditingController(
      text: product['price'].toString(),
    );
    final descController = TextEditingController(text: product['desc']);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text("Edit Product"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Product Name",
                    ),
                  ),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Price (₹)"),
                  ),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: "Description"),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                onPressed: () {
                  setState(() {
                    topProducts[index]['name'] = nameController.text;
                    topProducts[index]['price'] =
                        double.tryParse(priceController.text) ?? 0;
                    topProducts[index]['desc'] = descController.text;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("✅ Product updated successfully!"),
                      backgroundColor: const Color(0xFF00838F),
                    ),
                  );
                },
                child: const Text("Save"),
              ),
            ],
          ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder:
              (_) => Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          product['image'],
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product['name'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "₹${product['price']}",
                      style: const TextStyle(
                        fontSize: 16,
                        color: const Color(0xFF00838F),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product['desc'] ?? "No description available.",
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _editProduct(topProducts.indexOf(product));
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text("Edit"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00838F),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            setState(() {
                              topProducts.remove(product);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "🗑 Deleted ${product['name']} successfully",
                                ),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          },
                          icon: const Icon(Icons.delete),
                          label: const Text("Delete"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    product['image'],
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                product['name'],
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                "₹${product['price'].toStringAsFixed(2)}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- MAIN UI ----------------
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        primaryColor: const Color(0xFF00838F),
        scaffoldBackgroundColor: Colors.cyan.shade50,
        appBarTheme: const AppBarTheme(
          backgroundColor: const Color(0xFF00838F),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF00838F),
          secondary: Colors.cyanAccent,
        ),
      ),
      child: Scaffold(
        drawer: const WholesalerDrawer(),
        appBar: const WholesalerAppBar(title: "Wholesaler"),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCard("Orders Today", "120", Colors.cyan),
                  _buildStatCard("Pending Shipments", "35", Colors.orange),
                  _buildStatCard("Inventory Alerts", "8", Colors.red),
                ],
              ),
              const SizedBox(height: 16),

              // Carousel
              Column(
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      height: 160,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      onPageChanged: (index, reason) {
                        setState(() => _currentIndex = index);
                      },
                    ),
                    items:
                        carouselImages
                            .map(
                              (url) => ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  url,
                                  fit: BoxFit.cover,
                                  width: 1000,
                                ),
                              ),
                            )
                            .toList(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children:
                        carouselImages
                            .asMap()
                            .entries
                            .map(
                              (entry) => Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      _currentIndex == entry.key
                                          ? Colors.cyan
                                          : Colors.cyan.withOpacity(0.3),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Sales Report
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.cyan.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Sales Report",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan.shade900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildReportItem("Today", "₹12,500"),
                            _buildReportItem("This Week", "₹85,000"),
                            _buildReportItem("This Month", "₹3,50,000"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Quick Actions
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      _buildQuickAction(
                        context,
                        Icons.add_box,
                        "Add Product",
                        WholesalerAddProductPage(products: []),
                      ),
                      const SizedBox(width: 12),
                      _buildQuickAction(
                        context,
                        Icons.local_offer,
                        "Create Offer",
                        CreateOfferPage(offers: []),
                      ),
                      const SizedBox(width: 12),
                      _buildQuickAction(
                        context,
                        Icons.shopping_bag,
                        "Buy Product",
                        WholesalerBuyProduct(),
                      ),
                      const SizedBox(width: 12),
                      _buildQuickAction(
                        context,
                        Icons.inventory,
                        "Stock",
                        WholesalerStockPage(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                "Top Products",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.cyan.shade900,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              GridView.count(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children:
                    topProducts
                        .map((product) => _buildProductCard(product))
                        .toList(),
              ),
            ],
          ),
        ),

        // ✅ Floating AI Assistant Button
        floatingActionButton: ScaleTransition(
          scale: _fadeAnim,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8E2DE2),
                      Color(0xFF4A00E0),
                      Color(0xFF00E5FF),
                    ],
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
                  heroTag: "aiAssistantFAB",
                  backgroundColor: Colors.black.withOpacity(0.15),
                  elevation: 0,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SupplyChainChatbotApp(),
                      ),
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
          ),
        ),
      ),
    );
  }

  // 🔹 Small UI helpers
  Widget _buildStatCard(String title, String count, Color color) => Container(
    width: 110,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          count,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  Widget _buildQuickAction(
    BuildContext context,
    IconData icon,
    String label,
    Widget page,
  ) => InkWell(
    onTap:
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        ),
    borderRadius: BorderRadius.circular(12),
    child: Container(
      width: 110,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.cyan.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: Colors.cyan.shade900),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.cyan.shade900, fontSize: 14),
          ),
        ],
      ),
    ),
  );

  Widget _buildReportItem(String title, String value) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.cyan.shade900,
        ),
      ),
      const SizedBox(height: 4),
      Text(title, style: TextStyle(color: Colors.cyan.shade700, fontSize: 14)),
    ],
  );
}

// ------------------- AppBar -------------------
class WholesalerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const WholesalerAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: Builder(
        builder:
            (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, size: 30),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const WholesalerNotificationsPage(),
              ),
            );
          },
        ),
        SizedBox(width: 5),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => WholesalerProfilePage(
                        wholesalerEmail: "kal@gmail.com",
                      ),
                ),
              );
            },
            // child: const CircleAvatar(
            // backgroundColor: const Color(0xFF00838F),
            child: Icon(
              Icons.person,
              size: 30,
              // ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// ------------------- Drawer -------------------
class WholesalerDrawer extends StatelessWidget {
  const WholesalerDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.cyan),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.store,
                    color: const Color(0xFF00838F),
                    size: 32,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Wholesaler Name",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                Text(
                  "wholesaler@email.com",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          _drawerItem(Icons.home, "Home", () {
            Navigator.pop(context);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const WholesalerWHomePage()),
            );
          }),
          _drawerItem(Icons.inventory, "Products", () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => WholesalerProduct()),
            );
          }),
          _drawerItem(Icons.list_alt, "Orders", () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WholesalerOrdersPage()),
            );
          }),
          _drawerItem(Icons.local_offer, "Offers", () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WholesalerOffersPage(offers: []),
              ),
            );
          }),
          _drawerItem(Icons.forum, "Forum", () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ForumApp()),
            );
          }),
          const Divider(),
          _drawerItem(Icons.settings, "Settings", () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SettingsWPage()),
            );
          }),
          _drawerItem(Icons.logout, "Logout", () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => ProLoginPage()),
              (route) => false,
            );
          }),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.cyan.shade700),
      title: Text(title, style: TextStyle(color: Colors.cyan.shade900)),
      onTap: onTap,
    );
  }
}

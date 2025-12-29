import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lottie/lottie.dart';
import 'package:procopy/chatbot.dart';
import 'package:procopy/features/retailer%20dashboard/Settings_R_.dart';
import 'package:procopy/features/retailer%20dashboard/add_products_w_r.dart';
import 'package:procopy/features/retailer%20dashboard/create_offer_w_r_.dart';
import 'package:procopy/features/retailer%20dashboard/offer_view_r.dart';
import 'package:procopy/features/retailer%20dashboard/order_view_r.dart';
import 'package:procopy/features/retailer%20dashboard/retailer-notification.dart';
import 'package:procopy/features/retailer%20dashboard/retailer_buy_products.dart';
import 'package:procopy/features/retailer%20dashboard/retailer_product.dart';
import 'package:procopy/features/retailer%20dashboard/retailer_profile.dart';
import 'package:procopy/features/retailer%20dashboard/retailer_stock_page.dart';
import 'package:procopy/forumdemo.dart';
import 'package:procopy/setteing.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:procopy/view/Add_product_view.dart';
import 'package:procopy/view/offer_view.dart';

class RetailerHomePage extends StatefulWidget {
  const RetailerHomePage({super.key});

  @override
  State<RetailerHomePage> createState() => _RetailerHomePageState();
}

class _RetailerHomePageState extends State<RetailerHomePage>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  int _currentIndex = 0;

  // 🔹 Carousel Images
  final List<String> carouselImages = [
    'https://tse4.mm.bing.net/th/id/OIP.cSlHLyPipSGLuIyE3eAWpwHaHa?rs=1&pid=ImgDetMain&o=7&rm=3',
    'https://m.media-amazon.com/images/I/71i4oozbg4L.SL1500.jpg',
    'https://m.media-amazon.com/images/I/51AhfN8lAlL.jpg',
    'https://th.bing.com/th/id/OIP.e3FEH5KldAYGFUdFAaDONwHaLM?w=115&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3',
  ];

  // 🔹 Top Products
  final List<Map<String, dynamic>> topProducts = [
    {
      "name": "Sandalwood Incense Sticks",
      "price": 80.0,
      "desc": "Natural sandalwood incense with calming fragrance.",
      "image":
          "https://images.tcdn.com.br/img/img_prod/693313/incenso_natural_sandalwood_incense_sticks_nikhils_1077_2_20190801173518.jpg",
    },
    {
      "name": "Rose Fragrance Agarbatti",
      "price": 90.0,
      "desc": "Fresh rose-scented incense for relaxation and peace.",
      "image":
          "https://tse2.mm.bing.net/th/id/OIP.Tq2NPRCn48skr7PleT1X3gHaHa?rs=1&pid=ImgDetMain&o=7&rm=3",
    },
    {
      "name": "Jasmine Incense Pack",
      "price": 95.0,
      "desc": "Long-lasting jasmine aroma perfect for worship.",
      "image":
          "https://th.bing.com/th/id/R.228fd61ff85edebb2f0f5f82ff9904d3?rik=Bkd8gSeFvm%2fl8w&riu=http%3a%2f%2fwww.atlantacandlesandincense.com%2fmm5%2fgraphics%2fassets%2fimages%2fproduct_images%2fd%2f630%2fhex_pr_jasmine__48251.jpg&ehk=9SGgPweqRes11SX9DLbBC4gl7YuhoHCNvfwClDHv21g%3d&risl=&pid=ImgRaw&r=0",
    },
    {
      "name": "Lavender Premium Sticks",
      "price": 110,
      "desc": "Premium lavender incense for relaxation and calm.",
      "image":
          "https://th.bing.com/th/id/R.ede0de17611e7a09d8a319ef22f674a4?rik=gN9Ogbvvbyep3w&riu=http%3a%2f%2fhemfragrances.com%2fcdn%2fshop%2fproducts%2fHEMLavenderPremiumIncenseSticks_Size1_1200x1200.jpg%3fv%3d1646215746&ehk=zH1cKE5BJQqaY93RQpQjPDbpORGoXSMBjvxfmLhJvhI%3d&risl=&pid=ImgRaw&r=0",
    },
  ];

  @override
  void initState() {
    super.initState();

    // ✅ Animation setup
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose(); // ✅ prevent leaks
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        primaryColor: const Color(0xFF00838F),
        scaffoldBackgroundColor: Colors.cyan.shade50,
      ),
      child: Scaffold(
        appBar: const RetailerAppBar(title: "Retailer "),
        drawer: const RetailerDrawer(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCard("Orders", "65", Colors.cyan),
                  _buildStatCard("Pending", "12", Colors.orange),
                  _buildStatCard("Offers", "8", Colors.red),
                ],
              ),
              const SizedBox(height: 16),

              // 🔹 Carousel
              Column(
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      height: 160,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      onPageChanged: (index, reason) {
                        setState(() {
                          _currentIndex = index;
                        });
                      },
                    ),
                    items:
                        carouselImages.map((url) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              width: 1000,
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children:
                        carouselImages.asMap().entries.map((entry) {
                          return Container(
                            width: 8.0,
                            height: 8.0,
                            margin: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 4.0,
                            ),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  _currentIndex == entry.key
                                      ? Colors.cyan
                                      : Colors.cyan.withOpacity(0.3),
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 🔹 Chart
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.cyan.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Purchase Summary (This Month)",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine:
                                (value) => FlLine(
                                  color: Colors.cyan.shade200,
                                  strokeWidth: 0.8,
                                ),
                          ),
                          titlesData: FlTitlesData(show: true),
                          borderData: FlBorderData(
                            show: true,
                            border: Border.all(
                              color: Colors.cyan.shade200,
                              width: 1,
                            ),
                          ),
                          minY: 0,
                          maxY: 7,
                          lineBarsData: [
                            LineChartBarData(
                              spots: const [
                                FlSpot(0, 3),
                                FlSpot(1, 4.2),
                                FlSpot(2, 2.8),
                                FlSpot(3, 5.5),
                                FlSpot(4, 3.9),
                                FlSpot(5, 6.2),
                                FlSpot(6, 4.8),
                              ],
                              isCurved: true,
                              color: Colors.cyan.shade700,
                              barWidth: 3,
                              belowBarData: BarAreaData(
                                show: true,
                                color: Colors.cyan.withOpacity(0.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 🔹 Quick Actions
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildQuickAction(
                      context,
                      Icons.add_box,
                      "Add Product",
                      RetailerAddProductPage(products: []),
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
                      RetailerBuyProducts(),
                    ),
                    const SizedBox(width: 12),
                    _buildQuickAction(
                      context,
                      Icons.inventory,
                      "Stock",
                      RetailerStockPage(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Text(
                "Top Products",
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              GridView.count(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: topProducts.map((p) => _buildProductCard(p)).toList(),
              ),
            ],
          ),
        ),

        // ✅ Floating AI FAB with animation
        floatingActionButton: ScaleTransition(
          scale: _fadeAnim,
          child: Container(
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
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String count, Color color) {
    return Container(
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
  }

  Widget _buildQuickAction(
    BuildContext context,
    IconData icon,
    String label,
    Widget destinationPage,
  ) {
    return InkWell(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => destinationPage),
          ),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.cyan.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: Colors.cyan.shade900),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: Colors.cyan.shade900)),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Card(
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
    );
  }
}

// ---------------- AppBar ----------------
class RetailerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const RetailerAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: const Color(0xFF00838F),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none),
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RetailerNotificationsPage(),
                ),
              ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => RetailerProfilePage(
                        retailerEmail: 'kshitija2@gmail.com',
                      ),
                ),
              );
            },
            child: const CircleAvatar(
              backgroundColor: const Color(0xFF00838F),
              child: Icon(Icons.person, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// ---------------- Drawer ----------------
class RetailerDrawer extends StatelessWidget {
  const RetailerDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.cyan),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.storefront,
                    color: const Color(0xFF00838F),
                    size: 32,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Retailer Name",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                Text(
                  "retailer@email.com",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          _drawerItem(Icons.home, "Home", () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const RetailerHomePage()),
            );
          }),
          _drawerItem(Icons.shopping_bag, "Products", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => RetailerProductsPage()),
            );
          }),
          _drawerItem(Icons.list_alt, "Orders", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => RetailerOrdersPage()),
            );
          }),
          _drawerItem(Icons.local_offer, "Offers", () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RetailerCreateOffersPage(offers: []),
              ),
            );
          }),
          _drawerItem(Icons.forum_outlined, "Forum", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ForumApp()),
            );
          }),
          _drawerItem(Icons.settings, "Settings", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SettingsRPage()),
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
      title: Text(title),
      onTap: onTap,
    );
  }
}

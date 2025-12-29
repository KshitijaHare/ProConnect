import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:procopy/chatbot.dart';
import 'package:procopy/features/company%20dashboard/salesmen_screen.dart';
import 'package:procopy/features/company%20dashboard/setting_c_screen.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:procopy/forumdemo.dart';
import 'package:procopy/notofication.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Screens
import 'package:procopy/features/company%20dashboard/products/incense_stick.dart';
import 'package:procopy/features/company%20dashboard/products/pouch.dart';
import 'package:procopy/features/company%20dashboard/products/zipper.dart';
import 'package:procopy/features/company%20dashboard/products/dhoop.dart';
import 'package:procopy/features/company%20dashboard/orders_screen.dart';
import 'package:procopy/features/company%20dashboard/reports_screen.dart';
import 'package:procopy/features/company%20dashboard/profile_c_screen.dart';
import 'package:procopy/features/company%20dashboard/products_screen.dart';
import 'package:procopy/features/splash/salesman%20dashboard/overview/active_salesmen.dart';
import 'package:procopy/features/splash/dashboard/notification_company.dart';

class CompanyDashboardScreen extends StatefulWidget {
  final String username;

  const CompanyDashboardScreen({
    super.key,
    required this.username,
    required Null Function(bool value) onDarkModeChanged,
  });

  @override
  State<CompanyDashboardScreen> createState() => _CompanyDashboardScreenState();
}

class _CompanyDashboardScreenState extends State<CompanyDashboardScreen>
    with TickerProviderStateMixin {
  bool hasUnread = false;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _listenToNotifications();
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

  /// 🔹 Firestore listener for unread notifications
  void _listenToNotifications() {
    FirebaseFirestore.instance
        .collection('AddProductsNotifications')
        .where('read', isEqualTo: false)
        .snapshots()
        .listen((snapshot) {
          setState(() {
            hasUnread = snapshot.docs.isNotEmpty;
          });
        });
  }

  /// 🔹 Logout with confirmation
  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text("Log Out"),
            content: const Text("Are you sure you want to log out?"),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(
                  "Cancel",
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
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  "Logout",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => ProLoginPage()),
        (route) => false,
      );
    }
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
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
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            );
          }),
          const SizedBox(width: 10),
          _buildIconButton(Icons.account_circle_outlined, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProfileCPage()),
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
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCarousel(),
          const SizedBox(height: 24),
          _buildSectionTitle('Overview'),
          const SizedBox(height: 12),
          _buildOverviewGrid(),
          const SizedBox(height: 24),
          _buildSectionTitle('Products'),
          const SizedBox(height: 12),
          _buildCategoriesRow(),
          const SizedBox(height: 24),
          _buildSectionTitle('Recent Activities'),
          const SizedBox(height: 12),
          _buildActivitiesList(),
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
            'assets/forest2.jpeg',
            'assets/forest3.webp',
            'assets/forest4.jpeg',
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
        'title': 'Products',
        'value': '178',
        'icon': Icons.inventory_2_outlined,
        'screen': ProductsScreen(),
      },
      {
        'title': 'Total Orders',
        'value': '124',
        'icon': Icons.receipt_long_outlined,
        'screen': OrderScreen(),
      },
      {
        'title': 'Revenue',
        'value': '₹12.8Cr',
        'icon': Icons.currency_rupee_outlined,
        'screen': ReportsScreen(),
      },
      {
        'title': 'Salesmen',
        'value': '5',
        'icon': Icons.people_outline,
        'screen': SalesmenScreen(),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 10,
        childAspectRatio: 1.14,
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

  Widget _buildCategoriesRow() {
    final categories = [
      {'label': 'Box Packing', 'screen': BoxPackingScreen(category: 'Box')},
      {'label': 'Pouch Packing', 'screen': PouchScreen(category: 'Pouch')},
      {'label': 'Zipper Pouch', 'screen': ZipperScreen(category: 'Zipper')},
      {'label': 'Dhoop Sticks', 'screen': DhoopSticks(category: 'Dhoop Stick')},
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

  Widget _buildActivitiesList() {
    final activities = [
      {
        'icon': Icons.check_circle_outline,
        'title': 'Order #456 completed',
        'subtitle': '2 hours ago',
        'color': const Color(0xFF69F0AE),
      },
      {
        'icon': Icons.warning_amber_outlined,
        'title': 'Stock low for Part #A204',
        'subtitle': 'Yesterday',
        'color': const Color(0xFFFFD54F),
      },
      {
        'icon': Icons.person_add_alt_outlined,
        'title': 'New salesman added – Rahul Patil',
        'subtitle': '2 days ago',
        'color': const Color(0xFF00838F),
      },
    ];

    return ListView.separated(
      itemCount: activities.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final activity = activities[index];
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
                color: (activity['color'] as Color).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                activity['icon'] as IconData,
                color: activity['color'] as Color,
                size: 24,
              ),
            ),
            title: Text(
              activity['title'] as String,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                activity['subtitle'] as String,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF00838F),
              size: 18,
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
              accountEmail: const Text("company@procopy.com"),
              currentAccountPicture: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  color: Colors.white,
                ),
                child: const Icon(
                  Icons.business,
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
            _buildDrawerItem(Icons.receipt_long_outlined, "Orders", () {
              Navigator.pop(context);
              _navigateTo(context, OrderScreen());
            }),
            _buildDrawerItem(Icons.bar_chart_outlined, "Reports", () {
              Navigator.pop(context);
              _navigateTo(context, ReportsScreen());
            }),
            _buildDrawerItem(Icons.people_outline, "Salesmen", () {
              Navigator.pop(context);
              _navigateTo(context, SalesmenScreen());
            }),
            _buildDrawerItem(Icons.inventory_2_outlined, "Products", () {
              Navigator.pop(context);
              _navigateTo(context, ProductsScreen());
            }),
            _buildDrawerItem(Icons.forum_outlined, "Forum", () {
              Navigator.pop(context);
              _navigateTo(context, ForumApp());
            }),
            _buildDrawerItem(Icons.settings_outlined, "Setting", () {
              Navigator.pop(context);
              _navigateTo(context, SettingsPage());
            }),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(color: Colors.white30, thickness: 1),
            ),
            _buildDrawerItem(Icons.logout, "Logout", () {
              Navigator.pop(context);
              _logout(context);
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

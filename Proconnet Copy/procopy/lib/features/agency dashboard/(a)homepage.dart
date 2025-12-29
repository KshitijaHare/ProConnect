import 'package:lottie/lottie.dart';
import 'package:procopy/features/agency%20dashboard/agencyADDproduct.dart';
import 'package:procopy/chatbot.dart';
import 'package:procopy/features/agency%20dashboard/setting_agency.dart';
import 'package:procopy/features/agency%20dashboard/stockspage.dart';
import 'package:procopy/features/notifications/agency_notification.dart';
import 'package:procopy/features/notifications/transporter_notifiication.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:procopy/forumdemo.dart';
import 'package:procopy/notofication.dart';
import 'package:procopy/offerspage.dart';
import 'package:procopy/features/agency%20dashboard/orderspage.dart';
import 'package:procopy/paymentpage.dart';
import 'package:procopy/features/agency%20dashboard/profileapage.dart';
import 'package:procopy/setteing.dart';
import 'package:procopy/skp.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Homepage extends StatefulWidget {
  final String username;
  final String email;

  const Homepage({
    super.key,
    required this.username,
    required this.email,
    Future<void> Function(ThemeMode mode)? onThemeChanged,
  });

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage>
    with SingleTickerProviderStateMixin {
  final TextEditingController searchController = TextEditingController();
  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  bool _showChart = true;

  int _activeProducts = 12;
  double _totalRevenue = 45200;
  int _pendingOrders = 8;
  int _newClients = 5;

  final List<FlSpot> _salesSpots = const [
    FlSpot(0, 2),
    FlSpot(1, 3.5),
    FlSpot(2, 4),
    FlSpot(3, 5.8),
    FlSpot(4, 4.5),
    FlSpot(5, 6),
  ];

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _entranceController.forward(),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(milliseconds: 800));
    _entranceController
      ..reset()
      ..forward();
  }

  void _navigateByTitle(BuildContext context, String title) {
    switch (title) {
      case "Active Products":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StocksApage()),
        );
        break;
      case "Total Revenue":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PaymentPage(cartItems: [])),
        );
        break;
      case "Orders":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OrdersAPage()),
        );
        break;
      case "Add Products":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AgencyAddScreen()),
        );
        break;
      default:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("$title clicked")));
    }
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(widget.username),
            accountEmail: Text(widget.email),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 45, color: Colors.cyan),
            ),
            decoration: BoxDecoration(color: Colors.cyan[400]),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text("Home"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined),
            title: const Text("Orders"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersAPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.warning_amber),
            title: const Text("Stock"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StocksApage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.forum_outlined),
            title: const Text("Forum"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ForumScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text("Settings"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsAPage()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => ProLoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _quickActionSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Wrap(
        runSpacing: 6,
        children: [
          ListTile(
            leading: const Icon(Icons.add_box_outlined, color: Colors.cyan),
            title: const Text("Add Product"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AgencyAddScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.monetization_on_outlined,
              color: Colors.green,
            ),
            title: const Text("Payments"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PaymentPage(cartItems: [])),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.local_offer_outlined,
              color: Colors.orange,
            ),
            title: const Text("Create Offer"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OfferPage()),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _tabs = [
      Scaffold(
        drawer: _buildDrawer(context),
        appBar: AppBar(
          backgroundColor: Colors.cyan[400],
          title: const Text(
            "Home",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none),
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => const AgencyNotificationsPage(
                                agencyId: 'demo_agency_001',
                              ),
                        ),
                      ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    height: 12,
                    width: 12,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.account_circle_rounded),
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AgencyProfilePage(),
                    ),
                  ),
            ),
          ],
        ),
        body: _homeTab(),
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
                      Color(0xFF8E2DE2), // Deep purple
                      Color(0xFF4A00E0), // Royal violet
                      Color(0xFF00E5FF), // Cyan glow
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
                padding: const EdgeInsets.all(2.5), // Border thickness
                child: FloatingActionButton(
                  heroTag: "aiAssistantFAB",
                  backgroundColor: Colors.black.withOpacity(
                    0.15,
                  ), // subtle transparent dark
                  elevation: 0,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) =>
                                SupplyChainChatbotApp(), // 👈 New page with back button
                      ),
                    );
                  },
                  child: ClipOval(
                    child: Lottie.asset(
                      'assets/lottie/AI Robot.json', // 👈 your AI animation
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              // const SizedBox(height: 15),
            ],
          ),
        ),
      ),

      OrdersAPage(),
      StocksApage(),
      ForumScreen(),
      SettingsAPage(),
    ];

    return Scaffold(
      backgroundColor: Colors.cyan[50],
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF00838F),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.warning_amber),
            label: 'Stock',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.forum_outlined),
            label: 'Forum',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  // ------------------- HOME TAB -------------------
  Widget _homeTab() {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const Text(
                  "Business Overview",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 700;
                    return GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isWide ? 4 : 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: isWide ? 1.2 : 1.05,
                      ),
                      children: [
                        _buildInfoCard(
                          "In Stock",
                          "$_activeProducts",
                          Icons.inventory_2_outlined,
                          const Color(0xFF00838F),
                          onTap:
                              () =>
                                  _navigateByTitle(context, "Active Products"),
                        ),
                        _buildInfoCard(
                          "Total Revenue",
                          "\$${_totalRevenue.toStringAsFixed(0)}",
                          Icons.monetization_on_outlined,
                          Colors.green,
                          onTap:
                              () => _navigateByTitle(context, "Total Revenue"),
                        ),
                        _buildInfoCard(
                          "Orders",
                          "$_pendingOrders",
                          Icons.pending_actions_outlined,
                          Colors.orange,
                          onTap: () => _navigateByTitle(context, "Orders"),
                        ),
                        _buildInfoCard(
                          "Add Products",
                          "$_newClients",
                          Icons.person_add_alt_1_outlined,
                          Colors.purple,
                          onTap:
                              () => _navigateByTitle(context, "Add Products"),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  child: _chartCard(showLine: _showChart),
                ),
                const SizedBox(height: 18),
                _recentOrdersCard(),
                const SizedBox(height: 18),
                const Text(
                  "Recent Activity",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _activityTile(
                  Icons.trending_up,
                  "Revenue +12%",
                  "Compared to last month",
                ),
                _activityTile(
                  Icons.person_add,
                  "5 new products",
                  "Recent products",
                ),
                _activityTile(
                  Icons.local_offer,
                  "2 offers applied",
                  "This week",
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    Color accent, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: accent.withOpacity(0.12),
                  child: Icon(icon, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                color: accent,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: TextButton(
                onPressed: onTap,
                child: Text("View", style: TextStyle(color: accent)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chartCard({required bool showLine}) {
    return Container(
      key: ValueKey(showLine),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.shade100.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Sales Analytics",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Icon(
                  showLine ? Icons.pie_chart_outline : Icons.show_chart,
                  color: Colors.cyan[400],
                ),
                onPressed: () => setState(() => _showChart = !_showChart),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (showLine)
            SizedBox(
              height: 210,
              child: LineChart(
                LineChartData(
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchTooltipData: LineTouchTooltipData(
                      // tooltipBgColor: Colors.black87,
                    ),
                  ),
                  gridData: FlGridData(show: true, drawVerticalLine: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: const Color(0xFF00838F),
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.cyan.shade100,
                      ),
                      dotData: FlDotData(show: true),
                      spots: _salesSpots,
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 210,
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            value: 40,
                            color: const Color(0xFF00838F),
                            title: "Box Packet",
                            radius: 46,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          PieChartSectionData(
                            value: 28,
                            color: Colors.green,
                            title: "Zipper Packet",
                            radius: 40,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          PieChartSectionData(
                            value: 20,
                            color: Colors.orange,
                            title: "Dhoop Stick",
                            radius: 36,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          PieChartSectionData(
                            value: 12,
                            color: Colors.purple,
                            title: "Camphor",
                            radius: 32,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        sectionsSpace: 4,
                        centerSpaceRadius: 35,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LegendRow(
                          color: const Color(0xFF00838F),
                          label: "Box packet",
                        ),
                        SizedBox(height: 8),
                        LegendRow(color: Colors.green, label: "Zipper packet"),
                        SizedBox(height: 8),
                        LegendRow(color: Colors.orange, label: "Dhoop Stick"),
                        SizedBox(height: 8),
                        LegendRow(color: Colors.purple, label: "Camphor"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _recentOrdersCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(1, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Recent Orders",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(
              Icons.shopping_bag_outlined,
              color: const Color(0xFF00838F),
            ),
            title: const Text("Order #1234"),
            subtitle: const Text("2 items • \$320"),
            trailing: const Text(
              "Delivered",
              style: TextStyle(color: Colors.green),
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.shopping_bag_outlined,
              color: const Color(0xFF00838F),
            ),
            title: const Text("Order #1235"),
            subtitle: const Text("5 items • \$820"),
            trailing: const Text(
              "Pending",
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.cyan.withOpacity(0.15),
        child: Icon(icon, color: Colors.cyan),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
    );
  }
}

class LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  const LegendRow({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}

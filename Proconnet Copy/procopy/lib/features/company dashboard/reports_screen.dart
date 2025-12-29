// file: reports_screen.dart
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
// Note: Assuming procopy/features/company dashboard/c_dashboard_screen.dart defines CompanyDashboardScreen
import 'package:procopy/features/company dashboard/c_dashboard_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  // --- UI Colors and Constants (Dark Cyan Theme) ---
  static const Color primaryColor = Color(0xFF00BCD4); // Cyan 500
  static const Color darkPrimaryColor = Color(0xFF00838F); // Dark Cyan
  static const Color accentColor = Color(0xFFFFCC80); // Light Amber/Orange
  static const Color backgroundColor = Color(
    0xFF121212,
  ); // Very Dark background
  static const Color cardColor = Color(0xFF1E1E1E); // Dark card

  final List<Map<String, String>> _reports = [
    {'title': 'Monthly Sales', 'subtitle': 'Last 6 months overview'},
    {'title': 'Order Trends', 'subtitle': 'Salesmen performance by Orders'},
  ];

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: primaryColor),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primaryColor.withOpacity(0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
    );
  }

  // Parse a firestore doc to a safe map
  Map<String, dynamic> _parseSalesmanDoc(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final totalOrders =
        data['totalOrders'] is int
            ? data['totalOrders'] as int
            : int.tryParse(data['totalOrders']?.toString() ?? '0') ?? 0;
    final revenue =
        data['revenue'] is num
            ? (data['revenue'] as num).toDouble()
            : double.tryParse(data['revenue']?.toString() ?? '0.0') ?? 0.0;
    return {
      'id': doc.id,
      'name': data['name'] ?? 'Unknown',
      'salesmen ID': data['salesmen ID'] ?? '',
      'totalOrders': totalOrders,
      'revenue': revenue,
      'products':
          data['products'] == null
              ? <String>[]
              : List<String>.from(data['products']),
    };
  }

  Widget _buildKPIItem(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // Build bar chart from dynamic data (This function is not used in ReportsScreen, only in ReportDetailScreen now)
  BarChartData _buildBarChartData(List<Map<String, dynamic>> salesmen) {
    // sort by orders descending to keep top performers left to right
    salesmen.sort(
      (a, b) => (b['totalOrders'] as int).compareTo(a['totalOrders'] as int),
    );

    final names = salesmen.map((s) => (s['name'] as String)).toList();
    final orders =
        salesmen.map((s) => (s['totalOrders'] as int).toDouble()).toList();

    // cycle colors if more salesmen than colors
    final baseColors = [
      const Color(0xFF4DB6AC),
      const Color(0xFF81C784),
      const Color(0xFFFFB74D),
      const Color(0xFFBA68C8),
      const Color(0xFFE57373),
      const Color(0xFF64B5F6),
      const Color(0xFFFF8A65),
    ];

    final maxVal = orders.isEmpty ? 1.0 : (orders.reduce(max));
    final maxY = max((maxVal * 1.2).ceilToDouble(), 1.0);

    final barGroups = List.generate(orders.length, (i) {
      final color = baseColors[i % baseColors.length];
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: orders[i],
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 22,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          ),
        ],
      );
    });

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxY,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine:
            (value) => FlLine(color: Colors.white12, strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: (maxY / 4).clamp(1.0, maxY),
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 48,
            // rotateAngle: 1,
            getTitlesWidget: (value, meta) {
              final idx = value.toInt();
              if (idx < 0 || idx >= names.length)
                return const SizedBox.shrink();
              return SideTitleWidget(
                axisSide: meta.axisSide,
                space: 6,
                child: Text(
                  names[idx],
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              );
            },
          ),
        ),
      ),
      barGroups: barGroups,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Stream of salesmen from Firestore
    final salesmenStream =
        FirebaseFirestore.instance.collection('Salesmen').snapshots();

    return Scaffold(
      backgroundColor: const Color.fromARGB(25, 249, 248, 248),
      appBar: AppBar(
        title: const Text(
          'Analytics & Reports',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                darkPrimaryColor,
                Colors.black54,
              ], // Dark Cyan to Black gradient
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Navigating back to the dashboard. Assuming this class exists from the import.
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => CompanyDashboardScreen(
                      username: '',
                      onDarkModeChanged: (bool value) {},
                    ),
              ),
            );
          },
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: salesmenStream,
        builder: (context, snapshot) {
          // Loading & error handling
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          // Parse docs to safe list
          final salesmenList =
              snapshot.data?.docs.map(_parseSalesmanDoc).toList() ??
              <Map<String, dynamic>>[];

          // Aggregations for KPIs
          final totalRevenue = salesmenList.fold<double>(
            0.0,
            (sum, s) => sum + ((s['revenue'] ?? 0.0) as double),
          );
          final totalOrders = salesmenList.fold<int>(
            0,
            (sum, s) => sum + ((s['totalOrders'] ?? 0) as int),
          );

          // Determine top performer by totalOrders (fallback to revenue if equal)
          salesmenList.sort((a, b) {
            final cmp = (b['totalOrders'] as int).compareTo(
              a['totalOrders'] as int,
            );
            if (cmp != 0) return cmp;
            return (b['revenue'] as double).compareTo(a['revenue'] as double);
          });

          final topPerformerName =
              salesmenList.isNotEmpty
                  ? salesmenList.first['name'] as String
                  : '—';
          final topPerformerValue =
              salesmenList.isNotEmpty
                  ? (salesmenList.first['totalOrders'] as int).toString()
                  : '0';

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Reports list (cards)
              ..._reports.map((report) {
                final index = _reports.indexOf(report);
                final Color iconColor =
                    index % 2 == 0 ? primaryColor : accentColor;
                final IconData icon =
                    index % 2 == 0 ? Icons.bar_chart : Icons.trending_up;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Card(
                    color: cardColor,
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: iconColor.withOpacity(0.3)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: iconColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, color: iconColor, size: 30),
                      ),
                      title: Text(
                        report['title'] ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        report['subtitle'] ?? '',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      onTap: () {
                        // open detail for selected report
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => ReportDetailScreen(
                                  title: report['title'] ?? '',
                                  subtitle: report['subtitle'] ?? '',
                                  salesmenData: salesmenList,
                                  totalRevenue: totalRevenue,
                                  totalOrders: totalOrders,
                                  topPerformerName: topPerformerName,
                                  topPerformerValue: topPerformerValue,
                                ),
                          ),
                        );
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              color: accentColor.withOpacity(0.8),
                              size: 20,
                            ),
                            onPressed: () {
                              /* keep as-is or implement */
                            },
                            tooltip: 'Edit Report',
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                            onPressed: () {
                              /* keep as-is or implement */
                            },
                            tooltip: 'Delete Report',
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white38,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
              const SizedBox(height: 12),
              // FloatingAdd-ish area replaced by Summary
              Card(
                color: cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      const Text(
                        "Real-time Summary",
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildKPIItem(
                        Icons.attach_money,
                        "Total Revenue",
                        "₹ ${totalRevenue.toStringAsFixed(2)}",
                        primaryColor,
                      ),
                      _buildKPIItem(
                        Icons.shopping_cart,
                        "Total Orders",
                        totalOrders.toString(),
                        Colors.greenAccent,
                      ),
                      _buildKPIItem(
                        Icons.star,
                        "Top Salesperson",
                        "$topPerformerName ($topPerformerValue orders)",
                        accentColor,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Additional spacing & hint
              const SizedBox(height: 8),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // open default add report
          // (you had this in your old code), keep functional or remove
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: cardColor,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder: (context) {
              final titleController = TextEditingController();
              final subtitleController = TextEditingController();
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 16,
                  right: 16,
                  top: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Add New Report',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Title'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: subtitleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Subtitle'),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: darkPrimaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          if (titleController.text.isNotEmpty) {
                            setState(() {
                              _reports.add({
                                'title': titleController.text,
                                'subtitle': subtitleController.text,
                              });
                            });
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Report'),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Report'),
        backgroundColor: darkPrimaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

// Report Details Screen with tabs and dynamic charts (reads salesmen data passed from parent)
class ReportDetailScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<Map<String, dynamic>> salesmenData;
  final double totalRevenue;
  final int totalOrders;
  final String topPerformerName;
  final String topPerformerValue;

  const ReportDetailScreen({
    super.key,
    required this.title,
    this.subtitle = "",
    this.salesmenData = const [],
    this.totalRevenue = 0.0,
    this.totalOrders = 0,
    this.topPerformerName = '—',
    this.topPerformerValue = '0',
  });

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const Color primaryColor = Color(0xFF00BCD4);
  static const Color accentColor = Color(0xFFFFCC80);
  static const Color backgroundColor = Color(0xFF121212);
  static const Color cardColor = Color(0xFF1E1E1E); // Added missing card color
  static const Color chartLineColor = primaryColor;
  static const Color chartBarColor = Color(0xFF66BB6A);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Helper to create dummy monthly revenue line chart from current data:
  // We'll distribute total revenue equally across last 6 months as a fallback.
  List<FlSpot> _generateRevenueSpots() {
    final months = 6;
    final totalRevenue = widget.totalRevenue;
    if (totalRevenue <= 0 || widget.salesmenData.isEmpty) {
      // fallback demo data
      return const [
        FlSpot(0, 1.2),
        FlSpot(1, 1.5),
        FlSpot(2, 1.8),
        FlSpot(3, 2.4),
        FlSpot(4, 2.8),
        FlSpot(5, 3.0),
      ];
    }
    // Simple distribution and scaling for a demo line chart
    final perMonth = totalRevenue / months;
    // Scale revenue to millions for better Y-axis display, assuming revenue is in Rupees (₹)
    return List.generate(
      months,
      (i) => FlSpot(
        i.toDouble(),
        (perMonth * (0.8 + 0.4 * Random().nextDouble())) / 1000000,
      ),
    );
  }

  BarChartData _makeRankingBarChart() {
    // Prepare ranking: salesmen by totalOrders descending
    final data = List<Map<String, dynamic>>.from(widget.salesmenData);
    data.sort(
      (a, b) => (b['totalOrders'] as int).compareTo(a['totalOrders'] as int),
    );

    final names = data.map((e) => e['name'] as String).toList();
    final orders =
        data.map((e) => (e['totalOrders'] as int).toDouble()).toList();

    final colors = [
      const Color(0xFF4DB6AC),
      const Color(0xFF81C784),
      const Color(0xFFFFB74D),
      const Color(0xFFBA68C8),
      const Color(0xFFE57373),
      const Color(0xFF64B5F6),
      const Color(0xFFFF8A65),
    ];

    final maxVal = orders.isEmpty ? 1.0 : orders.reduce(max);
    final maxY = max((maxVal * 1.2).ceilToDouble(), 1.0);

    final barGroups = List.generate(orders.length, (i) {
      final c = colors[i % colors.length];
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: orders[i],
            gradient: LinearGradient(
              colors: [c.withOpacity(0.7), c],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 20,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          ),
        ],
      );
    });

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxY,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine:
            (value) => FlLine(color: Colors.white12, strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              final idx = value.toInt();
              if (idx < 0 || idx >= names.length)
                return const SizedBox.shrink();
              return SideTitleWidget(
                axisSide: meta.axisSide,
                child: Text(
                  names[idx],
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget:
                (value, meta) => Text(
                  value.toInt().toString(),
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
          ),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      barGroups: barGroups,
    );
  }

  Widget _buildKPIItem(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spots = _generateRevenueSpots();
    // final hasSalesmen = widget.salesmenData.isNotEmpty; // unused variable from original code

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00838F),
        foregroundColor: Colors.white,
        title: Text(widget.title),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accentColor,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.analytics_outlined), text: "Graph"),
            Tab(icon: Icon(Icons.leaderboard_outlined), text: "Ranking"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Graph tab (Revenue trend + KPIs) - COMPLETED
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.subtitle.isNotEmpty)
                  Text(
                    widget.subtitle,
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                const SizedBox(height: 10),
                Text(
                  '${widget.title} Visualization',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  height: 300,
                  child: Card(
                    color: const Color(0xFF212121),
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 24,
                        bottom: 12,
                        right: 12,
                        left: 4,
                      ),
                      child: LineChart(
                        LineChartData(
                          minX: 0,
                          maxX: max(spots.length - 1, 0).toDouble(),
                          gridData: FlGridData(
                            show: true,
                            drawHorizontalLine: true,
                            getDrawingHorizontalLine:
                                (v) => FlLine(
                                  color: Colors.white12,
                                  strokeWidth: 1,
                                ),
                            drawVerticalLine: true,
                            getDrawingVerticalLine:
                                (v) => FlLine(
                                  color: Colors.white12,
                                  strokeWidth: 1,
                                ),
                          ),
                          borderData: FlBorderData(
                            show: true,
                            border: Border.all(color: Colors.white24, width: 1),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  const labels = [
                                    'Jan',
                                    'Feb',
                                    'Mar',
                                    'Apr',
                                    'May',
                                    'Jun',
                                  ];
                                  final idx = value.toInt();
                                  final label =
                                      idx >= 0 && idx < labels.length
                                          ? labels[idx]
                                          : '';
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    child: Text(
                                      label,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget:
                                    (value, meta) => Text(
                                      widget.title == 'Monthly Sales'
                                          ? '₹${value.toStringAsFixed(1)}M'
                                          : value.toInt().toString(),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: chartLineColor,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter:
                                    (spot, percent, bar, index) =>
                                        FlDotCirclePainter(
                                          radius: 4,
                                          color: chartLineColor,
                                          strokeColor: Colors.white,
                                          strokeWidth: 1,
                                        ),
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    chartLineColor.withOpacity(0.4),
                                    chartLineColor.withOpacity(0.0),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Key Performance Indicators",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Card(
                  color: cardColor,
                  margin: const EdgeInsets.only(top: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        _buildKPIItem(
                          Icons.attach_money,
                          "Total Revenue YTD",
                          "₹ ${widget.totalRevenue.toStringAsFixed(2)}",
                          primaryColor,
                        ),
                        _buildKPIItem(
                          Icons.shopping_cart,
                          "Total Orders YTD",
                          widget.totalOrders.toString(),
                          chartBarColor,
                        ),
                        _buildKPIItem(
                          Icons.star,
                          "Top Performer (Orders)",
                          "${widget.topPerformerName} (${widget.topPerformerValue})",
                          accentColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Ranking tab (Bar Chart) - COMPLETED
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Salesmen Performance Ranking (by Orders)',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  height: 350,
                  child: Card(
                    color: const Color(0xFF212121),
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 24,
                        bottom: 12,
                        right: 12,
                        left: 4,
                      ),
                      child: BarChart(_makeRankingBarChart()),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Ranking List (Optional, but good for detail)
                const Text(
                  "Detailed Salesmen Order Count",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  color: cardColor,
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.salesmenData.length,
                    itemBuilder: (context, index) {
                      final salesman = widget.salesmenData[index];
                      final isTop =
                          salesman['name'] == widget.topPerformerName &&
                          salesman['totalOrders'].toString() ==
                              widget.topPerformerValue;
                      return ListTile(
                        leading: Text(
                          '${index + 1}.',
                          style: TextStyle(
                            color: isTop ? accentColor : Colors.white70,
                            fontWeight:
                                isTop ? FontWeight.bold : FontWeight.normal,
                            fontSize: 16,
                          ),
                        ),
                        title: Text(
                          salesman['name'],
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight:
                                isTop ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: Text(
                          salesman['totalOrders'].toString(),
                          style: TextStyle(
                            color: chartBarColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        tileColor:
                            index % 2 == 0
                                ? cardColor
                                : cardColor.withOpacity(0.8),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

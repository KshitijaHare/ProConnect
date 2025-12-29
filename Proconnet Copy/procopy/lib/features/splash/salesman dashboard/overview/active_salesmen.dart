import 'package:flutter/material.dart';
//import 'package:procopy/features/splash/salesman%20dashboard/add_salesman_screen.dart';
import 'package:procopy/features/splash/dashboard/add_salesman_screen.dart';

// EarningsScreen for detailed salesman and company earnings
class EarningsScreen extends StatelessWidget {
  final double salesmanTotalEarnings;
  final double salesmanPendingCommission;
  final double companyTotalDistributedCommissions;
  final double companyOutstandingCommissions;
  final String salesmanName;
  final String companyName;

  const EarningsScreen({
    Key? key,
    required this.salesmanTotalEarnings,
    required this.salesmanPendingCommission,
    required this.companyTotalDistributedCommissions,
    required this.companyOutstandingCommissions,
    required this.salesmanName,
    required this.companyName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Earnings for $salesmanName'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Company: $companyName',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              title: const Text(
                'Salesman Earnings',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              children: [
                _buildCard(
                  'Total Earnings',
                  '₹ ${salesmanTotalEarnings.toStringAsFixed(2)}',
                  Icons.monetization_on,
                  Colors.green,
                ),
                _buildCard(
                  'Pending Commission',
                  '₹ ${salesmanPendingCommission.toStringAsFixed(2)}',
                  Icons.hourglass_empty,
                  Colors.orange,
                ),
              ],
            ),
            ExpansionTile(
              title: const Text(
                'Company Commissions',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              children: [
                _buildCard(
                  'Distributed Commissions',
                  '₹ ${companyTotalDistributedCommissions.toStringAsFixed(2)}',
                  Icons.account_balance_wallet,
                  Colors.blue,
                ),
                _buildCard(
                  'Outstanding Commissions',
                  '₹ ${companyOutstandingCommissions.toStringAsFixed(2)}',
                  Icons.warning_amber_rounded,
                  Colors.redAccent,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              height: 200,
              color: Colors.cyan[50],
              child: const Center(
                child: Text(
                  'Performance Chart Placeholder',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Card(
      color: Colors.cyan[50],
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, size: 36, color: iconColor),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        trailing: Text(value, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}

class ActiveSalesmenScreen extends StatefulWidget {
  const ActiveSalesmenScreen({Key? key}) : super(key: key);

  @override
  State<ActiveSalesmenScreen> createState() => _ActiveSalesmenScreenState();
}

class _ActiveSalesmenScreenState extends State<ActiveSalesmenScreen> {
  List<Salesman> salesmen = [];
  List<Salesman> filteredSalesmen = [];
  String sortOption = 'Name';

  @override
  void initState() {
    super.initState();
    salesmen = [
      Salesman(
        name: 'Piyush Patil',
        companyName: 'Pune',
        active: true,
        sales: 150,
        earnings: 12000,
        pendingCommission: 500,
      ),
      Salesman(
        name: 'Swapnil Yadav',
        companyName: 'Mumbai',
        active: false,
        sales: 120,
        earnings: 10000,
        pendingCommission: 400,
      ),
      Salesman(
        name: 'Omkar Pawar',
        companyName: 'Satara',
        active: true,
        sales: 180,
        earnings: 14000,
        pendingCommission: 600,
      ),
      Salesman(
        name: 'Vikrant More',
        companyName: 'Nashik',
        active: true,
        sales: 180,
        earnings: 14000,
        pendingCommission: 600,
      ),
      Salesman(
        name: 'Sagar kale',
        companyName: 'Karad',
        active: true,
        sales: 140,
        earnings: 11000,
        pendingCommission: 350,
      ),
    ];
    filteredSalesmen = List.from(salesmen);
  }

  void _applySort() {
    List<Salesman> temp = List.from(salesmen);

    temp.sort((a, b) {
      if (sortOption == 'Name') return a.name.compareTo(b.name);
      if (sortOption == 'Sales') return b.sales.compareTo(a.sales);
      return 0;
    });

    setState(() => filteredSalesmen = temp);
  }

  void _changeSort(String? option) {
    if (option != null) {
      setState(() => sortOption = option);
      _applySort();
    }
  }

  Future<void> _refreshSalesmen() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      salesmen.shuffle();
      _applySort();
    });
  }

  // Dummy company commissions for display
  final double companyDistributedCommission = 25000.00;
  final double companyOutstandingCommission = 5000.00;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Salesmen'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: _changeSort,
            itemBuilder:
                (context) => const [
                  PopupMenuItem(value: 'Name', child: Text('Sort by Name')),
                  PopupMenuItem(value: 'Sales', child: Text('Sort by Sales')),
                ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshSalesmen,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredSalesmen.length,
          itemBuilder: (context, index) {
            final s = filteredSalesmen[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text('${s.name} (${s.companyName})'),
                subtitle: Text('Sales: ${s.sales}'),
                trailing: Icon(
                  s.active ? Icons.check_circle : Icons.cancel,
                  color: s.active ? Colors.green : Colors.red,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => EarningsScreen(
                            salesmanName: s.name,
                            companyName: s.companyName,
                            salesmanTotalEarnings: s.earnings,
                            salesmanPendingCommission: s.pendingCommission,
                            companyTotalDistributedCommissions:
                                companyDistributedCommission,
                            companyOutstandingCommissions:
                                companyOutstandingCommission,
                          ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to AddSalesmanScreen to add new salesman (assume imported)
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddSalesmanScreen()),
          );
        },
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        tooltip: 'Add Salesman',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class Salesman {
  final String name;
  final String companyName;
  final bool active;
  final int sales;
  final double earnings;
  final double pendingCommission;

  Salesman({
    required this.name,
    required this.companyName,
    required this.active,
    required this.sales,
    required this.earnings,
    required this.pendingCommission,
  });
}

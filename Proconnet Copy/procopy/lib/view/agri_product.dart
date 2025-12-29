import 'package:flutter/material.dart';

// ======================= MODEL =======================
class Product {
  final String id;
  final String name;
  final String sku;
  final double wholesalePrice;
  final int moq;
  final IconData icon;
  final String? imagePath; // <-- new field

  const Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.wholesalePrice,
    required this.moq,
    required this.icon,
    this.imagePath, // <-- optional
  });
}

final List<Product> mockProducts = [
  const Product(
      id: '1',
      name: 'Premium Wheat Seed',
      sku: 'AGR-W001',
      wholesalePrice: 15.0,
      moq: 100,
      icon: Icons.grass,
      imagePath: 'assets/agri1.png'), // <-- add this
  const Product(
      id: '2',
      name: 'Organic Fertilizer',
      sku: 'AGR-F005',
      wholesalePrice: 35.0,
      moq: 50,
      icon: Icons.science,
      imagePath: 'assets/agri2.png'),
  const Product(
      id: '3',
      name: 'Tractor Oil (20L)',
      sku: 'AGR-O102',
      wholesalePrice: 72.0,
      moq: 20,
      icon: Icons.local_gas_station,
      imagePath: 'assets/agri3.png'),
  const Product(
      id: '4',
      name: 'Pesticide Concentrate',
      sku: 'AGR-P010',
      wholesalePrice: 48.0,
      moq: 75,
      icon: Icons.pest_control,
      imagePath: 'assets/agri4.png'),
];

final List<Map<String, dynamic>> pastOrders = const [
  {
    'id': '#1023',
    'date': '2025-09-01',
    'amount': 12500.00,
    'status': 'Delivered'
  },
  {
    'id': '#1022',
    'date': '2025-08-15',
    'amount': 9800.00,
    'status': 'Processing'
  },
  {
    'id': '#1021',
    'date': '2025-07-28',
    'amount': 15000.00,
    'status': 'Cancelled'
  },
  {
    'id': '#1020',
    'date': '2025-07-05',
    'amount': 7200.00,
    'status': 'Delivered'
  },
];

// ======================= CONTROLLER =======================
class WholesalerController extends ChangeNotifier {
  final Map<String, int> _quantities = {};
  Map<String, int> get quantities => _quantities;

  void initializeQuantities(List<Product> products) {
    for (var product in products) {
      _quantities[product.id] = product.moq;
    }
  }

  void updateQuantity(String productId, int newQuantity) {
    final minQty = _quantities[productId] ?? 0;
    if (newQuantity < minQty) return;
    _quantities[productId] = newQuantity;
    notifyListeners();
  }

  double calculateTotal(List<Product> products) {
    double total = 0;
    for (var product in products) {
      total += (_quantities[product.id] ?? 0) * product.wholesalePrice;
    }
    return total;
  }

  void submitOrder(BuildContext context, List<Product> products, Color color) {
    double total = calculateTotal(products);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order Submitted! Total: \$${total.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void reorder(BuildContext context, String orderId, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Re-ordering $orderId...',
            style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
      ),
    );
  }
}

// ======================= VIEW =======================
class WholesalerDashboardScreen extends StatefulWidget {
  const WholesalerDashboardScreen({super.key});

  @override
  State<WholesalerDashboardScreen> createState() =>
      _WholesalerDashboardScreenState();
}

class _WholesalerDashboardScreenState extends State<WholesalerDashboardScreen> {
  final WholesalerController controller = WholesalerController();

  static const Color primaryCyan = Colors.cyan;
  static const Color darkCyan = Color(0xFF006064);
  static const Color lightCyan = Color(0xFFE0F7FA);

  @override
  void initState() {
    super.initState();
    controller.initializeQuantities(mockProducts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightCyan,
      drawer: Drawer(
        child: ListView(
          children: const [
            DrawerHeader(
              decoration: BoxDecoration(color: darkCyan),
              child: Text("Wholesaler Menu",
                  style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            ListTile(leading: Icon(Icons.dashboard), title: Text("Dashboard")),
            ListTile(leading: Icon(Icons.shopping_cart), title: Text("Orders")),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Wholesaler Dashboard'),
        backgroundColor: darkCyan,
        foregroundColor: Colors.white,
        leadingWidth: 100,
        leading: Builder(builder: (context) {
          return Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Go Back',
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Open Menu',
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ]);
        }),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Icon(Icons.notifications_active_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          DashboardHeaderCard(primaryColor: primaryCyan, darkColor: darkCyan),
          const SizedBox(height: 25),
          Text('Quick Bulk Order',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: darkCyan)),
          const Divider(color: primaryCyan, thickness: 2, endIndent: 150),
          const SizedBox(height: 15),
          QuickOrderTable(
              controller: controller,
              products: mockProducts,
              primaryColor: primaryCyan),
          const SizedBox(height: 35),
          Text('Past Orders & Re-order',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: darkCyan)),
          const Divider(color: primaryCyan, thickness: 2, endIndent: 100),
          const SizedBox(height: 15),
          OrderHistoryList(controller: controller, primaryColor: primaryCyan),
        ]),
      ),
    );
  }
}

// ---------------- HEADER ----------------
class DashboardHeaderCard extends StatelessWidget {
  final Color primaryColor;
  final Color darkColor;
  const DashboardHeaderCard(
      {super.key, required this.primaryColor, required this.darkColor});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Welcome Back, AgroWholesalers Ltd.',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: darkColor)),
          const SizedBox(height: 15),
          Wrap(spacing: 20, runSpacing: 15, children: [
            DashboardMetric(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Credit Limit',
                value: '\$50,000',
                color: primaryColor),
            DashboardMetric(
                icon: Icons.pending_actions_outlined,
                label: 'Open Orders',
                value: '8',
                color: Colors.orange.shade700),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: const Text('Downloading B2B Price List...',
                      style: TextStyle(color: Colors.white)),
                  backgroundColor: darkColor,
                ));
              },
              icon: const Icon(Icons.cloud_download, color: Colors.white),
              label: const Text('Download Price List',
                  style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12)),
            ),
          ]),
        ]),
      ),
    );
  }
}

class DashboardMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const DashboardMetric(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: color, size: 24),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 15, color: Colors.grey)),
        Text(value,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color)),
      ]),
    ]);
  }
}

// ---------------- QUICK ORDER TABLE ----------------
class QuickOrderTable extends StatefulWidget {
  final WholesalerController controller;
  final List<Product> products;
  final Color primaryColor;
  const QuickOrderTable(
      {super.key,
      required this.controller,
      required this.products,
      required this.primaryColor});

  @override
  State<QuickOrderTable> createState() => _QuickOrderTableState();
}

class _QuickOrderTableState extends State<QuickOrderTable> {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
                color: widget.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8)),
            child: const Row(children: [
              SizedBox(width: 50),
              Expanded(
                  flex: 3,
                  child: Text('Product / SKU',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(
                  flex: 2,
                  child: Text('Price / MOQ',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(
                  flex: 2,
                  child: Text('Quantity',
                      style: TextStyle(fontWeight: FontWeight.bold))),
            ]),
          ),
          const SizedBox(height: 10),
          ...widget.products.map((product) {
            int currentQuantity =
                widget.controller.quantities[product.id] ?? product.moq;
            return Padding(
              key: ValueKey(product.id),
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Row(children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: widget.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: product.imagePath != null
                      ? Image.asset(product.imagePath!, fit: BoxFit.cover)
                      : Icon(product.icon,
                          color: widget.primaryColor, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                    flex: 3,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 16)),
                          Text('SKU: ${product.sku}',
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.grey)),
                        ])),
                Expanded(
                    flex: 2,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('\$${product.wholesalePrice}',
                              style: TextStyle(
                                  color: widget.primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          Text('MOQ: ${product.moq}',
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.grey)),
                        ])),
                Expanded(
                    flex: 2,
                    child: TextFormField(
                      initialValue: currentQuantity.toString(),
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                          isDense: true,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  BorderSide(color: widget.primaryColor))),
                      onChanged: (value) {
                        int? qty = int.tryParse(value);
                        if (qty != null) {
                          setState(() {
                            widget.controller.updateQuantity(product.id, qty);
                          });
                        }
                      },
                    )),
              ]),
            );
          }),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Total: \$${widget.controller.calculateTotal(widget.products).toStringAsFixed(2)}',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: widget.primaryColor),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () => widget.controller
                  .submitOrder(context, widget.products, widget.primaryColor),
              icon: const Icon(Icons.send, color: Colors.white),
              label: const Text('Place Bulk Order',
                  style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: widget.primaryColor),
            ),
          ),
        ]),
      ),
    );
  }
}

// ---------------- ORDER HISTORY ----------------
class OrderHistoryList extends StatelessWidget {
  final WholesalerController controller;
  final Color primaryColor;
  const OrderHistoryList(
      {super.key, required this.controller, required this.primaryColor});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: pastOrders.length,
      itemBuilder: (context, index) {
        final order = pastOrders[index];
        Color statusColor = order['status'] == 'Delivered'
            ? Colors.green
            : order['status'] == 'Processing'
                ? Colors.orange
                : Colors.red;

        return Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Order ${order['id']}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: primaryColor)),
                Text(order['date'],
                    style: const TextStyle(fontSize: 14, color: Colors.grey)),
              ]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Total: \$${order['amount']}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                Chip(
                    label: Text(order['status'],
                        style: const TextStyle(color: Colors.white)),
                    backgroundColor: statusColor),
              ]),
              const SizedBox(height: 10),
              if (order['status'] != 'Cancelled')
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        controller.reorder(context, order['id'], primaryColor),
                    icon: const Icon(Icons.refresh,
                        size: 20, color: Colors.white),
                    label: const Text('Re-order',
                        style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }
}

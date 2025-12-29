import 'package:flutter/material.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key, required List<Map<String, dynamic>> cartItems});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _filterStatus = "All";
  bool _sortAscending = true;
  int _sortColumnIndex = 0;

  final List<Map<String, dynamic>> _payments = [
    {
      "id": "#P1001",
      "client": "John Doe",
      "amount": 500,
      "status": "Pending",
      "date": "2025-10-02",
    },
    {
      "id": "#P1002",
      "client": "Sarah Lee",
      "amount": 1200,
      "status": "Completed",
      "date": "2025-09-28",
    },
    {
      "id": "#P1003",
      "client": "David Kim",
      "amount": 750,
      "status": "Completed",
      "date": "2025-09-25",
    },
    {
      "id": "#P1004",
      "client": "Emma Brown",
      "amount": 300,
      "status": "Pending",
      "date": "2025-09-24",
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int pendingTotal = _payments
        .where((p) => p["status"] == "Pending")
        .fold(0, (sum, p) => sum + (p["amount"] as int));

    int completedTotal = _payments
        .where((p) => p["status"] == "Completed")
        .fold(0, (sum, p) => sum + p["amount"] as int);

    int totalRevenue = pendingTotal + completedTotal;

    // Apply search and filter
    List<Map<String, dynamic>> filteredPayments = _payments.where((p) {
      final matchesSearch =
          p["client"].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p["id"].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus =
          _filterStatus == "All" ||
          p["status"].toLowerCase() == _filterStatus.toLowerCase();
      return matchesSearch && matchesStatus;
    }).toList();

    filteredPayments.sort((a, b) {
      final key = [
        "id",
        "client",
        "amount",
        "status",
        "date",
      ][_sortColumnIndex];
      final valA = a[key].toString();
      final valB = b[key].toString();
      return _sortAscending ? valA.compareTo(valB) : valB.compareTo(valA);
    });

    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan[400],
        title: const Text(
          "Payments",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.cyan[400],
        onPressed: () {
          _showAddPaymentSheet(context);
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                // Search bar
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyan.shade100,
                          blurRadius: 3,
                          spreadRadius: 1,
                          offset: const Offset(1, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search, color: Colors.cyan),
                        hintText: "Search payment by client or ID...",
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.only(top: 8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Filter dropdown
                Expanded(
                  flex: 1,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyan.shade100,
                          blurRadius: 3,
                          spreadRadius: 1,
                          offset: const Offset(1, 2),
                        ),
                      ],
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _filterStatus,
                        icon: const Icon(Icons.filter_alt, color: Colors.cyan),
                        onChanged: (value) {
                          setState(() => _filterStatus = value!);
                        },
                        items: const [
                          DropdownMenuItem(value: "All", child: Text("All")),
                          DropdownMenuItem(
                            value: "Pending",
                            child: Text("Pending"),
                          ),
                          DropdownMenuItem(
                            value: "Completed",
                            child: Text("Completed"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Payment Summary Cards
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PaymentSummaryCard(
                  title: "Pending Payments",
                  value: "\$$pendingTotal",
                  icon: Icons.hourglass_bottom_rounded,
                  color: Colors.orange,
                ),
                PaymentSummaryCard(
                  title: "Completed Payments",
                  value: "\$$completedTotal",
                  icon: Icons.check_circle_outline,
                  color: Colors.green,
                ),
                PaymentSummaryCard(
                  title: "Total Revenue",
                  value: "\$$totalRevenue",
                  icon: Icons.attach_money_rounded,
                  color: Colors.blue,
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Payment Table
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.shade100,
                    blurRadius: 3,
                    spreadRadius: 1,
                    offset: const Offset(1, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.cyan[300],
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Recent Transactions",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),

                  // Table or Empty Message
                  filteredPayments.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text("No payments found."),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            sortAscending: _sortAscending,
                            sortColumnIndex: _sortColumnIndex,
                            columns: [
                              DataColumn(
                                label: const Text("Payment ID"),
                                onSort: (index, ascending) {
                                  setState(() {
                                    _sortColumnIndex = index;
                                    _sortAscending = ascending;
                                  });
                                },
                              ),
                              DataColumn(
                                label: const Text("Client"),
                                onSort: (index, ascending) {
                                  setState(() {
                                    _sortColumnIndex = index;
                                    _sortAscending = ascending;
                                  });
                                },
                              ),
                              DataColumn(
                                label: const Text("Amount"),
                                numeric: true,
                                onSort: (index, ascending) {
                                  setState(() {
                                    _sortColumnIndex = index;
                                    _sortAscending = ascending;
                                  });
                                },
                              ),
                              const DataColumn(label: Text("Status")),
                              DataColumn(
                                label: const Text("Date"),
                                onSort: (index, ascending) {
                                  setState(() {
                                    _sortColumnIndex = index;
                                    _sortAscending = ascending;
                                  });
                                },
                              ),
                            ],
                            rows: filteredPayments.map((payment) {
                              Color statusColor =
                                  payment["status"] == "Completed"
                                  ? Colors.green
                                  : Colors.orange;

                              return DataRow(
                                cells: [
                                  DataCell(Text(payment["id"])),
                                  DataCell(Text(payment["client"])),
                                  DataCell(Text("\$${payment["amount"]}")),
                                  DataCell(
                                    Text(
                                      payment["status"],
                                      style: TextStyle(color: statusColor),
                                    ),
                                  ),
                                  DataCell(Text(payment["date"])),
                                ],
                                onSelectChanged: (selected) {
                                  if (selected == true) {
                                    _showPaymentDetails(context, payment);
                                  }
                                },
                              );
                            }).toList(),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Bottom Sheet for Payment Details
  void _showPaymentDetails(BuildContext context, Map<String, dynamic> payment) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              "Payment Details",
              style: Theme.of(
                context,
              ).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text("ID: ${payment["id"]}"),
            Text("Client: ${payment["client"]}"),
            Text("Amount: \$${payment["amount"]}"),
            Text("Status: ${payment["status"]}"),
            Text("Date: ${payment["date"]}"),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan[400],
                ),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                label: const Text("Close"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // NEW: Bottom Sheet Form for FAB that adds payment
  void _showAddPaymentSheet(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController idController = TextEditingController();
    final TextEditingController clientController = TextEditingController();
    final TextEditingController amountController = TextEditingController();
    String status = "Pending";
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (context, setStateSheet) => Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Add Payment",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: idController,
                    decoration: const InputDecoration(labelText: "Payment ID"),
                    validator: (value) => value == null || value.isEmpty
                        ? "Enter Payment ID"
                        : null,
                  ),
                  TextFormField(
                    controller: clientController,
                    decoration: const InputDecoration(labelText: "Client Name"),
                    validator: (value) => value == null || value.isEmpty
                        ? "Enter Client Name"
                        : null,
                  ),
                  TextFormField(
                    controller: amountController,
                    decoration: const InputDecoration(labelText: "Amount"),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        value == null || value.isEmpty ? "Enter Amount" : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Status: "),
                      DropdownButton<String>(
                        value: status,
                        onChanged: (value) {
                          if (value != null) {
                            setStateSheet(() => status = value);
                          }
                        },
                        items: const [
                          DropdownMenuItem(
                            value: "Pending",
                            child: Text("Pending"),
                          ),
                          DropdownMenuItem(
                            value: "Completed",
                            child: Text("Completed"),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text("Date: "),
                      TextButton(
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setStateSheet(() => selectedDate = picked);
                          }
                        },
                        child: Text("${selectedDate.toLocal()}".split(' ')[0]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan[400],
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        setState(() {
                          _payments.insert(0, {
                            "id": idController.text,
                            "client": clientController.text,
                            "amount": int.tryParse(amountController.text) ?? 0,
                            "status": status,
                            "date": "${selectedDate.toLocal()}".split(' ')[0],
                          });
                        });
                        Navigator.pop(context);
                      }
                    },
                    child: const Text("Add Payment"),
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

// Payment Summary Card Widget

class PaymentSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const PaymentSummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        height: 110,
        decoration: BoxDecoration(
          color: Colors.cyan[300],
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.cyan.shade100,
              blurRadius: 3,
              spreadRadius: 1,
              offset: const Offset(1, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

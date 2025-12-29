import 'package:flutter/material.dart';

class TransporterWalletPage extends StatefulWidget {
  const TransporterWalletPage({Key? key}) : super(key: key);

  @override
  State<TransporterWalletPage> createState() => _TransporterWalletPageState();
}

class _TransporterWalletPageState extends State<TransporterWalletPage> {
  double walletBalance = 15800.50;

  final List<Map<String, dynamic>> transactions = [
    {
      'date': '2025-11-03',
      'description': 'Delivery payment - Rose Incense Sticks',
      'amount': 1200.00,
      'type': 'Credit',
    },
    {
      'date': '2025-11-02',
      'description': 'Fuel expense for Agri Fertilizer delivery',
      'amount': -600.00,
      'type': 'Debit',
    },
    {
      'date': '2025-11-01',
      'description': 'Bonus for On-time Delivery (Organic Seeds)',
      'amount': 800.00,
      'type': 'Credit',
    },
    {
      'date': '2025-10-30',
      'description': 'Maintenance cost for delivery vehicle',
      'amount': -300.00,
      'type': 'Debit',
    },
  ];

  void _showTransactionDialog({
    Map<String, dynamic>? existingTransaction,
    int? index,
  }) {
    final TextEditingController descController = TextEditingController(
      text:
          existingTransaction != null ? existingTransaction['description'] : '',
    );
    final TextEditingController amountController = TextEditingController(
      text:
          existingTransaction != null
              ? existingTransaction['amount'].abs().toString()
              : '',
    );
    String type =
        existingTransaction != null ? existingTransaction['type'] : 'Credit';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            existingTransaction == null
                ? 'Add Transaction'
                : 'Edit Transaction',
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: 'Amount (₹)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items:
                      ['Credit', 'Debit']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                  onChanged: (val) => type = val!,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (descController.text.isEmpty ||
                    amountController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                  return;
                }

                final double enteredAmount =
                    double.tryParse(amountController.text) ?? 0;

                final newTransaction = {
                  'date': DateTime.now().toString().split(' ')[0],
                  'description': descController.text,
                  'amount': type == 'Credit' ? enteredAmount : -enteredAmount,
                  'type': type,
                };

                setState(() {
                  if (existingTransaction == null) {
                    transactions.insert(0, newTransaction);
                    walletBalance += newTransaction['amount'] as double;
                  } else if (index != null) {
                    final oldAmount = existingTransaction['amount'] as double;
                    walletBalance =
                        walletBalance -
                        oldAmount +
                        (newTransaction['amount'] as double);
                    transactions[index] = newTransaction;
                  }
                });

                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
              child: Text(existingTransaction == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteTransaction(int index) {
    final transaction = transactions[index];
    setState(() {
      walletBalance -= transaction['amount'];
      transactions.removeAt(index);
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Transaction deleted')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Wallet'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showTransactionDialog(),
            tooltip: 'Add Transaction',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 💰 Wallet Balance Card
            Card(
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Available Balance',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '₹${walletBalance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Transaction History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 🧾 Table Format
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: DataTable(
                    columnSpacing: 18,
                    headingRowColor: WidgetStateProperty.all(
                      Colors.cyan.shade100,
                    ),
                    border: TableBorder.all(color: Colors.grey.shade300),
                    columns: const [
                      DataColumn(
                        label: Text(
                          'Date',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Description',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Type',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Amount (₹)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Actions',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows:
                        transactions.asMap().entries.map((entry) {
                          final index = entry.key;
                          final tx = entry.value;
                          return DataRow(
                            cells: [
                              DataCell(Text(tx['date'])),
                              DataCell(
                                SizedBox(
                                  width: 200,
                                  child: Text(tx['description']),
                                ),
                              ),
                              DataCell(
                                Text(
                                  tx['type'],
                                  style: TextStyle(
                                    color:
                                        tx['type'] == 'Credit'
                                            ? Colors.green
                                            : Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  (tx['amount'] > 0 ? '+₹' : '-₹') +
                                      tx['amount'].abs().toStringAsFixed(2),
                                  style: TextStyle(
                                    color:
                                        tx['amount'] > 0
                                            ? Colors.green
                                            : Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              DataCell(
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'Edit') {
                                      _showTransactionDialog(
                                        existingTransaction: tx,
                                        index: index,
                                      );
                                    } else if (value == 'Delete') {
                                      _deleteTransaction(index);
                                    }
                                  },
                                  itemBuilder:
                                      (context) => [
                                        const PopupMenuItem(
                                          value: 'Edit',
                                          child: Text('Edit'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'Delete',
                                          child: Text('Delete'),
                                        ),
                                      ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

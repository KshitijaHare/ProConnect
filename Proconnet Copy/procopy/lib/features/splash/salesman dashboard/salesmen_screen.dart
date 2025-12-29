import 'package:flutter/material.dart';

class SalesmenScreen extends StatelessWidget {
  const SalesmenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final salesmen = [
      {'name': 'Rahul', 'region': 'Mumbai', 'orders': 35},
      {'name': 'Sneha', 'region': 'Pune', 'orders': 42},
      {'name': 'Amit', 'region': 'Nashik', 'orders': 28},
      {'name': 'Priya', 'region': 'Nagpur', 'orders': 50},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Active Salesmen')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: salesmen.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final salesman = salesmen[index];
          return InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (context) => SalesmanDetailScreen(name: salesman['name'] as String),
              ));
            },
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.person, color: Colors.cyan),
                title: Text(salesman['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Region: ${salesman['region']}'),
                trailing: Text('${salesman['orders']} orders', style: const TextStyle(fontSize: 16)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SalesmanDetailScreen extends StatelessWidget {
  final String name;

  const SalesmanDetailScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$name\'s Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: $name', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            const Text('Region: Assigned dynamically'),
            const SizedBox(height: 8),
            const Text('Total Orders: 42'),
            const SizedBox(height: 8),
            const Text('Performance: Excellent'),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

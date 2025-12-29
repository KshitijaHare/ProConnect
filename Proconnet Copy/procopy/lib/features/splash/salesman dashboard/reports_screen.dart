import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reports = [
      {'title': 'Total Sales', 'value': '₹45,000'},
      {'title': 'Orders This Month', 'value': '120'},
      {'title': 'Top Category', 'value': 'Electronics'},
      {'title': 'Active Salesmen', 'value': '8'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sales Summary',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...reports.map(
              (report) => Card(
                child: ListTile(
                  leading: const Icon(Icons.bar_chart, color: Colors.cyan),
                  title: Text(
                    report['title']!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Text(
                    report['value']!,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Monthly Overview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.cyan[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.network(
                'https://ppl-ai-code-interpreter-files.s3.amazonaws.com/web/direct-files/3740646abcd0d6a25bdf4ddcde4bc230/135aeb39-2424-4459-bcdb-dbf959bf18a7/2c5673b4.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Add your export functionality here
              },
              icon: const Icon(Icons.download),
              label: const Text('Export Report'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class VisitScreen extends StatefulWidget {
  const VisitScreen({super.key});

  @override
  State<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends State<VisitScreen> {
  bool checkedIn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visits')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.store_mall_directory_outlined),
              title: const Text('Acme Stores'),
              subtitle: const Text('1.2 km • 10:00 AM'),
              trailing: FilledButton(
                onPressed: () => setState(() => checkedIn = true),
                child: const Text('Check-in'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (checkedIn)
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('In-visit'),
                subtitle: const Text('Tap to check-out when done'),
                trailing: OutlinedButton(
                  onPressed: () => setState(() => checkedIn = false),
                  child: const Text('Check-out'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  // Sample production tasks list
  final List<ProductionTask> tasks = List.generate(
    10,
    (index) => ProductionTask(
      name: 'Task ${index + 1}',
      description: 'Description of production task ${index + 1}',
      status: index % 3 == 0 ? 'Completed' : 'Pending',
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Production'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(task.name),
              subtitle: Text(task.description),
              trailing: Text(
                task.status,
                style: TextStyle(
                  color: task.status == 'Completed' ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                // You can navigate to production task detail here
                // Navigator.push(context, ...);
              },
            ),
          );
        },
      ),
    );
  }
}

class ProductionTask {
  final String name;
  final String description;
  final String status;

  ProductionTask({
    required this.name,
    required this.description,
    required this.status,
  });
}

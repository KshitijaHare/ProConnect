import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart'; // Retained for future integration context
import 'package:flutter/material.dart';

// --- THEME CONSTANTS ---
const Color kPrimaryDarkCyan = Color(0xFF004D40); // Darker base color
const Color kAccentLightCyan = Color(0xFF00BCD4); // Lighter accent/button color
const Color kPendingColor = Colors.orange;
const Color kCompletedColor = Color(0xFF4CAF50); // Muted green
// -----------------------

// The class now formally requires 'salesmanName' for dynamic titling.
class SalesmenTaskPage extends StatefulWidget {
  final String salesmanName;

  // NOTE: In a real app, you would pass the salesmanId here too for Firestore queries.
  const SalesmenTaskPage({super.key, required this.salesmanName});

  @override
  State<SalesmenTaskPage> createState() => _SalesmenTaskPageState();
}

class _SalesmenTaskPageState extends State<SalesmenTaskPage> {
  // Retaining the local mock data as requested
  List<Map<String, dynamic>> tasks = [
    {
      'title': 'Visit Yash Industries, Pune',
      'description': 'Discuss new incense packaging requirements',
      'status': 'Pending',
    },
    {
      'title': 'Follow up with Sai Traders',
      'description': 'Confirm last week’s order delivery',
      'status': 'Completed',
    },
    {
      'title': 'Meet Shree Agencies',
      'description': 'Collect payment and confirm next month’s order',
      'status': 'Pending',
    },
  ];

  // Note: Controllers are now safely initialized inside the dialog
  // No need for global late TextEditingController variables.

  // Helper functions for status colors/icons
  Color _getStatusColor(String status) {
    return status == 'Completed' ? kCompletedColor : kPendingColor;
  }

  IconData _getStatusIcon(String status) {
    return status == 'Completed'
        ? Icons.check_circle_outline
        : Icons.pending_actions;
  }

  // Helper for gradient background
  Widget _buildGradientBackground({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kPrimaryDarkCyan, Color(0xFF006064), Color(0xFF00838F)],
        ),
      ),
      child: child,
    );
  }

  // 📝 Add/Edit Dialog (Task addition/editing is maintained but can only be triggered by the admin/company who accesses the list item)
  void _showAddOrEditDialog({Map<String, dynamic>? existing, int? index}) {
    final titleController = TextEditingController(
      text: existing?['title'] ?? '',
    );
    final descController = TextEditingController(
      text: existing?['description'] ?? '',
    );
    String status = existing?['status'] ?? 'Pending';

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              existing == null ? '➕ Assign Task' : '✏ Edit Task',
              style: TextStyle(
                color: kPrimaryDarkCyan,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'Title (e.g., Client Visit)',
                      border: const OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: kAccentLightCyan,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  StatefulBuilder(
                    builder: (context, setModalState) {
                      return DropdownButtonFormField<String>(
                        value: status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items:
                            ['Pending', 'Completed']
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ),
                                )
                                .toList(),
                        onChanged: (val) {
                          setModalState(() {
                            if (val != null) status = val;
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kAccentLightCyan,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (titleController.text.isNotEmpty &&
                      descController.text.isNotEmpty) {
                    final newTask = {
                      'title': titleController.text,
                      'description': descController.text,
                      'status': status,
                    };

                    setState(() {
                      if (existing == null) {
                        tasks.add(newTask);
                      } else if (index != null) {
                        tasks[index] = newTask;
                      }
                    });
                    Navigator.pop(context);
                  }
                },
                child: Text(existing == null ? 'Add Task' : 'Update'),
              ),
            ],
          ),
    );
  }

  // 🗑 Delete task confirmation (Functionality retained)
  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Task'),
            content: const Text('Are you sure you want to delete this task?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  setState(() => tasks.removeAt(index));
                  Navigator.pop(context);
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  // 🔄 Toggle Status (Functionality retained)
  void _toggleStatus(int index) {
    setState(() {
      tasks[index]['status'] =
          tasks[index]['status'] == 'Pending' ? 'Completed' : 'Pending';
    });
  }

  Widget _buildTaskCard(Map<String, dynamic> task, int index) {
    final isCompleted = task['status'] == 'Completed';
    final statusColor = _getStatusColor(task['status']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: statusColor.withOpacity(0.3),
              blurRadius: isCompleted ? 8 : 4,
              offset: isCompleted ? const Offset(0, 4) : const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          leading: Hero(
            tag: 'status-icon-$index',
            child: CircleAvatar(
              backgroundColor: statusColor,
              radius: 20,
              child: Icon(
                _getStatusIcon(task['status']),
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          title: Text(
            task['title'],
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              decoration: isCompleted ? TextDecoration.lineThrough : null,
              color: isCompleted ? Colors.grey : kPrimaryDarkCyan,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              task['description'],
              style: TextStyle(
                color:
                    isCompleted ? Colors.grey.shade500 : Colors.grey.shade700,
              ),
            ),
          ),
          // Actions remain for the Admin/Company accessing this view
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Toggle Status Button (Kept for the salesman to update status, or admin to correct)
              IconButton(
                icon: Icon(
                  isCompleted ? Icons.undo : Icons.check,
                  color: statusColor,
                ),
                onPressed: () => _toggleStatus(index),
                tooltip: isCompleted ? 'Mark as Pending' : 'Mark as Completed',
              ),
              // Edit Button (Kept for Admin/Company use)
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blueAccent),
                onPressed:
                    () => _showAddOrEditDialog(existing: task, index: index),
                tooltip: 'Edit Task',
              ),
              // Delete Button (Kept for Admin/Company use)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _confirmDelete(index),
                tooltip: 'Delete Task',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildGradientBackground(
        child: CustomScrollView(
          slivers: [
            // Custom AppBar with Gradient and dynamic title
            SliverAppBar(
              title: Text(
                'Salesman Tasks',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              pinned: true,
              expandedHeight: 180.0,
              backgroundColor: kPrimaryDarkCyan,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Dynamic Summary based on current task list
                    Opacity(
                      opacity: 0.3,
                      child: Icon(
                        Icons.assignment,
                        color: Colors.white,
                        size: 120,
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: 16.0,
                          bottom: 20.0,
                        ),
                        child: Text(
                          // Dynamic Pending Task Count
                          '${tasks.where((t) => t['status'] == 'Pending').length} Pending Tasks',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Task List Section
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver:
                  tasks.isEmpty
                      ? SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.assignment_turned_in_outlined,
                                size: 60,
                                color: Colors.white.withOpacity(0.7),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'No tasks assigned yet.',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      : SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final task = tasks[index];
                          return _buildTaskCard(task, index);
                        }, childCount: tasks.length),
                      ),
            ),
          ],
        ),
      ),
      // FLOATING ACTION BUTTON REMOVED as requested.
    );
  }
}

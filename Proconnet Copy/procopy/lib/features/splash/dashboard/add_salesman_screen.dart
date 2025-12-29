import 'package:flutter/material.dart';
import 'package:procopy/features/splash/salesman%20dashboard/dashboard_screen.dart';

class AddSalesmanScreen extends StatefulWidget {
  const AddSalesmanScreen({super.key});

  @override
  State<AddSalesmanScreen> createState() => _AddSalesmanScreenState();
}

class _AddSalesmanScreenState extends State<AddSalesmanScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController newAreaController = TextEditingController();

  String selectedArea = 'North';
  final List<String> areas = ['North', 'South', 'East', 'West', 'Add new area...'];
  bool isAddingNewArea = false;

  void handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final name = nameController.text.trim();
      contactController.text.trim();
      // ignore: unused_local_variable
      final email = emailController.text.trim();
      // ignore: unused_local_variable
      final area = isAddingNewArea ? newAreaController.text.trim() : selectedArea;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Salesman "$name" added successfully')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen(username: 'Admin', role: '',)),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    contactController.dispose();
    emailController.dispose();
    newAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Salesman')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Salesman Name'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter salesman name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: contactController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Contact Number'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter contact number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter email';
                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  if (!emailRegex.hasMatch(value)) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              isAddingNewArea
                  ? TextFormField(
                      controller: newAreaController,
                      decoration: const InputDecoration(labelText: 'Enter new area'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Enter area' : null,
                    )
                  : DropdownButtonFormField<String>(
                      value: selectedArea,
                      items: areas
                          .map((area) => DropdownMenuItem(value: area, child: Text(area)))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          if (value == 'Add new area...') {
                            isAddingNewArea = true;
                            selectedArea = '';
                          } else {
                            selectedArea = value!;
                            isAddingNewArea = false;
                          }
                        });
                      },
                      decoration: const InputDecoration(labelText: 'Assigned Area'),
                      validator: (value) =>
                          (value == null || value.isEmpty) && !isAddingNewArea
                              ? 'Select an area'
                              : null,
                    ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: handleSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                ),
                child: const Text('Add Salesman'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

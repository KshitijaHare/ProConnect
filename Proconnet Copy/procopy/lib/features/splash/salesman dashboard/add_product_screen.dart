import 'package:flutter/material.dart';
import 'dashboard_screen.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController newCategoryController = TextEditingController();

  String selectedCategory = 'Incense Stick';
  final List<String> categories = [
    'Incense Stick',
    'Electronics',
    'Clothing',
    'Dairy products',
    'Add new category...',
  ];
  bool isAddingNewCategory = false;

  void handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final category = isAddingNewCategory
          ? newCategoryController.text.trim()
          : selectedCategory;
      final name = nameController.text.trim();
      final quantity = int.parse(quantityController.text.trim());
      final price = double.parse(priceController.text.trim());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Product "$name" added successfully in category "$category" with quantity $quantity and price \$${price.toStringAsFixed(2)}'),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const DashboardScreen(username: 'Admin', role: ''),
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    priceController.dispose();
    newCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (isAddingNewCategory)
                TextFormField(
                  controller: newCategoryController,
                  decoration:
                      const InputDecoration(labelText: 'Enter new category'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Enter category' : null,
                )
              else
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: categories
                      .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      if (value == 'Add new category...') {
                        isAddingNewCategory = true;
                        selectedCategory = '';
                      } else {
                        selectedCategory = value!;
                        isAddingNewCategory = false;
                      }
                    });
                  },
                  decoration: const InputDecoration(labelText: 'Category'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Select category' : null,
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter product name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantity'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter quantity';
                  if (int.tryParse(value) == null) return 'Enter valid quantity';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter price';
                  if (double.tryParse(value) == null) return 'Enter valid price';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: handleSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                ),
                child: const Text('Add Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

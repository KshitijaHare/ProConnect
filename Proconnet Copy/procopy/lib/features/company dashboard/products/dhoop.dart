import 'package:flutter/material.dart';

class DhoopSticks extends StatefulWidget {
  final String category;

  const DhoopSticks({super.key, required this.category});

  @override
  State<DhoopSticks> createState() => _DhoopSticksState();
}

class _DhoopSticksState extends State<DhoopSticks> {
  List<Map<String, String>> dhoopProducts = [
    {
      'name': 'Sandalwood Dhoop Sticks',
      'description': 'Soothing sandalwood fragrance for peace and positivity',
      'price': '₹120',
      'stock': '50',
    },
    {
      'name': 'Rose Dhoop Sticks',
      'description': 'Sweet floral aroma that uplifts and relaxes the mind',
      'price': '₹110',
      'stock': '40',
    },
    {
      'name': 'Mogra Dhoop Cones',
      'description': 'Traditional mogra scent perfect for prayer and meditation',
      'price': '₹130',
      'stock': '35',
    },
    {
      'name': 'Lavender Dhoop Sticks',
      'description': 'Calming lavender fragrance for stress relief and focus',
      'price': '₹125',
      'stock': '45',
    },
  ];

  void _showAddOrEditProductDialog({Map<String, String>? existing, int? index}) {
    final nameController = TextEditingController(text: existing?['name'] ?? '');
    final descriptionController =
        TextEditingController(text: existing?['description'] ?? '');
    final priceController = TextEditingController(text: existing?['price'] ?? '');
    final stockController = TextEditingController(text: existing?['stock'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add New Product' : 'Edit Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name')),
              TextField(
                  controller: descriptionController,
                  decoration:
                      const InputDecoration(labelText: 'Description')),
              TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price')),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  descriptionController.text.isNotEmpty &&
                  priceController.text.isNotEmpty &&
                  stockController.text.isNotEmpty) {
                final newProduct = {
                  'name': nameController.text,
                  'description': descriptionController.text,
                  'price': priceController.text,
                  'stock': stockController.text,
                };
                setState(() {
                  if (existing == null) {
                    dhoopProducts.add(newProduct);
                  } else if (index != null) {
                    dhoopProducts[index] = newProduct;
                  }
                });
                Navigator.pop(context);
              }
            },
            child: Text(existing == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteProduct(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content:
            const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              setState(() {
                dhoopProducts.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} Products'),
        backgroundColor: Colors.cyan.shade700,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: dhoopProducts.length,
        itemBuilder: (context, index) {
          final product = dhoopProducts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 3,
            child: SizedBox(
              height: 140,
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(9.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product['name']!,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(product['description']!),
                        const SizedBox(height: 4),
                        Text('Stock: ${product['stock']}',
                            style: TextStyle(color: Colors.grey[700])),
                        const SizedBox(height: 4),
                        Text(product['price']!,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal)),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => _showAddOrEditProductDialog(
                              existing: product, index: index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDeleteProduct(index),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.cyan.shade700,
        child: const Icon(Icons.add),
        onPressed: () => _showAddOrEditProductDialog(),
        tooltip: 'Add Product',
      ),
    );
  }
}

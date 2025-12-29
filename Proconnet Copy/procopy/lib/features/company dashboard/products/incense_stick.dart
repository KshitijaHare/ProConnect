import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart'; // 💡 New Dependency for animations

class BoxPackingScreen extends StatefulWidget {
  final String category;

  const BoxPackingScreen({super.key, required this.category});

  @override
  State<BoxPackingScreen> createState() => _BoxPackingScreenState();
}

class _BoxPackingScreenState extends State<BoxPackingScreen> {
  // Define the dark cyan color theme
  static const Color _primaryColor = Color(0xFF00838F); // Dark Cyan
  static const Color _secondaryColor = Color(0xFF4DD0E1); // Light Cyan

  List<Map<String, String>> incenseProducts = [
    {
      'name': 'Sandalwood Incense',
      'description': 'Relaxing sandalwood fragrance sticks',
      'price': '₹120',
      'stock': '50',
      'image': 'sandalwood',
    },
    {
      'name': 'Jasmine Incense',
      'description': 'Sweet jasmine aroma for calming effect',
      'price': '₹110',
      'stock': '75',
      'image': 'jasmine',
    },
    {
      'name': 'Rose Incense',
      'description': 'Floral rose fragrance sticks, perfect for prayer',
      'price': '₹130',
      'stock': '30',
      'image': 'rose',
    },
    {
      'name': 'Lavender Incense',
      'description': 'Calming lavender scent for meditation',
      'price': '₹125',
      'stock': '60',
      'image': 'lavender',
    },
  ];

  // --- Core Functionality (Kept as is) ---

  void _showAddOrEditProductDialog({Map<String, String>? existing, int? index}) {
    final nameController = TextEditingController(text: existing?['name'] ?? '');
    final descriptionController = TextEditingController(text: existing?['description'] ?? '');
    final priceController = TextEditingController(text: existing?['price'] ?? '');
    final stockController = TextEditingController(text: existing?['stock'] ?? '');

    // Placeholder for image key, not required for this local list, but good for future database use
    // final imageController = TextEditingController(text: existing?['image'] ?? ''); 

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add New Product' : 'Edit Product'),
        // 🎨 Applying theme color to the title text
        titleTextStyle: TextStyle(color: _primaryColor, fontSize: 20, fontWeight: FontWeight.bold),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                  maxLines: 2,
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price (e.g., ₹120)', border: OutlineInputBorder()),
                  keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: 'Stock Quantity', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            // 🎨 Apply theme color to the main action button
            style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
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
                  // Assign a default placeholder image for new products
                  'image': existing?['image'] ?? 'default', 
                };
                setState(() {
                  if (existing == null) {
                    incenseProducts.add(newProduct);
                  } else if (index != null) {
                    incenseProducts[index] = newProduct;
                  }
                });
                Navigator.pop(context);
              }
            },
            child: Text(existing == null ? 'Add Product' : 'Update Product'),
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
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                incenseProducts.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // 💡 Custom Widget for Product Placeholder Image
  Widget _buildProductImage(String? imageKey) {
    IconData icon;
    Color color;

    switch (imageKey) {
      case 'sandalwood':
        icon = Icons.spa;
        color = Colors.brown.shade400;
        break;
      case 'jasmine':
        icon = Icons.eco;
        color = Colors.pink.shade300;
        break;
      case 'rose':
        icon = Icons.favorite;
        color = Colors.red.shade400;
        break;
      case 'lavender':
        icon = Icons.self_improvement;
        color = Colors.deepPurple.shade300;
        break;
      default:
        icon = Icons.local_mall;
        color = _primaryColor;
    }

    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Icon(icon, color: color, size: 40),
    );
  }

  // --- Build UI ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.category} Products',
          style: const TextStyle(color: Colors.white),
        ),
        // 🎨 Attractive Gradient for AppBar
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryColor, _secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: incenseProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category_outlined, size: 80, color: _primaryColor.withOpacity(0.5)),
                  const SizedBox(height: 10),
                  const Text(
                    'No products in this category yet.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: incenseProducts.length,
              itemBuilder: (context, index) {
                final product = incenseProducts[index];
                final stockLevel = int.tryParse(product['stock'] ?? '0') ?? 0;
                Color stockColor = stockLevel > 50
                    ? Colors.green
                    : stockLevel > 10
                        ? Colors.orange
                        : Colors.red;

                // 💡 Animated Product Card
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                  shadowColor: _primaryColor.withOpacity(0.3),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🖼️ Product Image/Placeholder
                        _buildProductImage(product['image']),
                        const SizedBox(width: 15),

                        // 📋 Product Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name']!,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _primaryColor, // 🎨 Highlight name
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['description']!,
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    product['price']!,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: stockColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Stock: ${product['stock']}',
                                      style: TextStyle(
                                        color: stockColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // ✏️🗑️ Action Buttons
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () => _showAddOrEditProductDialog(existing: product, index: index),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDeleteProduct(index),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
                // Apply animation to each card
                .animate(delay: Duration(milliseconds: index * 100))
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.2, end: 0, duration: 400.ms);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditProductDialog(),
        // 🎨 Apply theme color to the FloatingActionButton
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        tooltip: 'Add New Product',
      ),
    );
  }
}
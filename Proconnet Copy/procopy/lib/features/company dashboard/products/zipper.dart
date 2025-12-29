import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ZipperScreen extends StatefulWidget {
  final String category;

  const ZipperScreen({super.key, required this.category});

  @override
  State<ZipperScreen> createState() => _ZipperScreenState();
}

class _ZipperScreenState extends State<ZipperScreen> {
  // Define the dark cyan color theme
  static const Color _primaryColor = Color(0xFF00838F); // Dark Cyan 700
  static const Color _secondaryColor = Color(0xFF4DD0E1); // Light Cyan
  static const Color _backgroundColor = Color(0xFFF5F5F5); // Light background

  // 🌸 Flower fragrance incense stick zipper pouch products with image keys
  List<Map<String, String>> zipperProducts = [
    {
      'name': 'Rose Zipper Incense Pouch',
      'description':
          'Premium rose fragrance incense sticks packed in resealable zipper pouch for freshness and long life.',
      'price': '₹4.50 / piece',
      'stock': '1100',
      'image': 'rose',
    },
    {
      'name': 'Jasmine Zipper Incense Pouch',
      'description':
          'Soothing jasmine-scented incense sticks in matte-finish zipper bag with aroma lock technology.',
      'price': '₹4.80 / piece',
      'stock': '950',
      'image': 'jasmine',
    },
    {
      'name': 'Mogra Zipper Incense Pouch',
      'description':
          'Traditional mogra aroma incense pouch with metallic finish and easy-open resealable zip for convenience.',
      'price': '₹5.00 / piece',
      'stock': '870',
      'image': 'mogra',
    },
    {
      'name': 'Lavender Zipper Incense Pouch',
      'description':
          'Relaxing lavender incense sticks in transparent window zipper pouch ensuring visibility and aroma retention.',
      'price': '₹4.90 / piece',
      'stock': '920',
      'image': 'lavender',
    },
    {
      'name': 'Sandalwood Zipper Incense Pouch',
      'description':
          'Classic sandalwood fragrance incense sticks in gold foil zipper pouch for elegant presentation.',
      'price': '₹5.20 / piece',
      'stock': '780',
      'image': 'sandalwood',
    },
    {
      'name': 'Lotus Zipper Incense Pouch',
      'description':
          'Fresh lotus-scented incense pouch with glossy laminated finish and tight-seal zipper design.',
      'price': '₹4.70 / piece',
      'stock': '890',
      'image': 'lotus',
    },
    {
      'name': 'Marigold Zipper Incense Pouch',
      'description':
          'Festive marigold incense sticks in eco-friendly paper zipper pouch for premium packing solution.',
      'price': '₹5.10 / piece',
      'stock': '800',
      'image': 'marigold',
    },
  ];

  // --- Core Functionality (Kept as is, with updated styling) ---

  void _showAddOrEditProductDialog({Map<String, String>? existing, int? index}) {
    final nameController = TextEditingController(text: existing?['name'] ?? '');
    final descriptionController = TextEditingController(text: existing?['description'] ?? '');
    final priceController = TextEditingController(text: existing?['price'] ?? '');
    final stockController = TextEditingController(text: existing?['stock'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add New Product' : 'Edit Product'),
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
                decoration: const InputDecoration(labelText: 'Price (e.g., ₹4.50 / piece)', border: OutlineInputBorder()),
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
                  'image': existing?['image'] ?? 'default', 
                };
                setState(() {
                  if (existing == null) {
                    zipperProducts.add(newProduct);
                  } else if (index != null) {
                    zipperProducts[index] = newProduct;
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
        content: Text('Are you sure you want to delete "${zipperProducts[index]['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                zipperProducts.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 💡 Custom Widget for Product Placeholder Image based on product name
  Widget _buildProductImage(String? imageKey) {
    IconData icon;
    Color color;

    // Mapping icons/colors to the type of incense/pouch
    switch (imageKey) {
      case 'rose':
        icon = Icons.local_florist;
        color = Colors.pink.shade300;
        break;
      case 'jasmine':
        icon = Icons.ac_unit;
        color = Colors.lightBlue.shade300;
        break;
      case 'mogra':
        icon = Icons.spa;
        color = Colors.yellow.shade700;
        break;
      case 'lavender':
        icon = Icons.self_improvement;
        color = Colors.deepPurple.shade300;
        break;
      case 'sandalwood':
        icon = Icons.forest;
        color = Colors.brown.shade400;
        break;
      case 'lotus':
        icon = Icons.pool;
        color = Colors.teal.shade300;
        break;
      case 'marigold':
        icon = Icons.sunny;
        color = Colors.orange.shade700;
        break;
      default:
        icon = Icons.category;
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
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          '${widget.category} Products',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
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
      body: zipperProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 80, color: _primaryColor.withOpacity(0.5)),
                  const SizedBox(height: 10),
                  const Text(
                    'No zipper pouch products recorded yet.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: zipperProducts.length,
              itemBuilder: (context, index) {
                final product = zipperProducts[index];
                final stockLevel = int.tryParse(product['stock'] ?? '0') ?? 0;
                Color stockColor = stockLevel > 900
                    ? Colors.green
                    : stockLevel > 700
                        ? Colors.orange
                        : Colors.red;

                // 💡 Animated Product Card: Elevated design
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
                                  fontSize: 17,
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
                                      border: Border.all(color: stockColor.withOpacity(0.5)),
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
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () => _showAddOrEditProductDialog(existing: product, index: index),
                              tooltip: 'Edit Product',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDeleteProduct(index),
                              tooltip: 'Delete Product',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
                // Apply animation to each card: Staggered Fade In and Slide Up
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
        tooltip: 'Add New Zipper Pouch Product',
      ),
    );
  }
}
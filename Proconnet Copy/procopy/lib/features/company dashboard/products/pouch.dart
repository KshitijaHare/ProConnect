import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Uncomment for actual Firestore use

class PouchScreen extends StatefulWidget {
  final String category;

  const PouchScreen({super.key, required this.category});

  @override
  State<PouchScreen> createState() => _PouchScreenState();
}

class _PouchScreenState extends State<PouchScreen> {
  // Define the dark cyan color theme
  static const Color _primaryColor = Color(0xFF00838F); // Dark Cyan
  static const Color _secondaryColor = Color(0xFF4DD0E1); // Light Cyan

  // Placeholder List for Product Data (simulate data structure from Firestore)
  List<Map<String, String>> pouchProducts = [
    {
      'name': 'Rose Incense Stick Pouch',
      'description': 'Floral rose fragrance incense sticks in premium metallic foil pouch for long-lasting freshness.',
      'price': '₹3.50 / piece',
      'stock': '1200',
      'image': 'rose',
    },
    {
      'name': 'Jasmine Incense Stick Pouch',
      'description': 'Sweet jasmine-scented agarbatti packed in airtight zipper pouch with elegant golden print.',
      'price': '₹3.80 / piece',
      'stock': '1000',
      'image': 'jasmine',
    },
    {
      'name': 'Mogra Incense Stick Pouch',
      'description': 'Rich traditional mogra aroma incense packed in stand-up kraft pouch with window view.',
      'price': '₹4.00 / piece',
      'stock': '900',
      'image': 'mogra',
    },
    {
      'name': 'Lavender Incense Stick Pouch',
      'description': 'Calming lavender-scented incense sticks in resealable zipper pouch maintaining fragrance.',
      'price': '₹4.20 / piece',
      'stock': '850',
      'image': 'lavender',
    },
    {
      'name': 'Sandalwood Incense Stick Pouch',
      'description': 'Classic sandalwood fragrance sticks packed in strong laminated pouch with glossy finish.',
      'price': '₹4.50 / piece',
      'stock': '750',
      'image': 'sandalwood',
    },
    {
      'name': 'Lotus Incense Stick Pouch',
      'description': 'Refreshing lotus fragrance incense sticks in attractive center seal pouch for spiritual use.',
      'price': '₹3.90 / piece',
      'stock': '950',
      'image': 'lotus',
    },
    {
      'name': 'Marigold Incense Stick Pouch',
      'description': 'Vibrant marigold aroma incense in eco-friendly kraft paper pouch for festive packaging.',
      'price': '₹4.30 / piece',
      'stock': '800',
      'image': 'marigold',
    },
  ];

  // --- Core Functionality (Adapted for UI refresh & Firestore simulation) ---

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
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()), maxLines: 2),
              const SizedBox(height: 10),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price (e.g., ₹3.50 / piece)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: stockController, decoration: const InputDecoration(labelText: 'Stock Quantity', border: OutlineInputBorder()), keyboardType: TextInputType.number),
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
                  'image': existing?['image'] ?? 'default', // Placeholder image logic
                  // 'firestoreId': existing?['firestoreId'] ?? '', // Placeholder for Firestore Document ID
                };
                
                setState(() {
                  if (existing == null) {
                    pouchProducts.add(newProduct);
                    // ⚙️ Firestore Simulation: Add new document to 'Pouchproducts' collection
                    // FirebaseFirestore.instance.collection('Pouchproducts').add(newProduct); 
                  } else if (index != null) {
                    pouchProducts[index] = newProduct;
                    // ⚙️ Firestore Simulation: Update existing document in 'Pouchproducts'
                    // FirebaseFirestore.instance.collection('Pouchproducts').doc(existing['firestoreId']).update(newProduct);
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
        content: Text('Are you sure you want to delete "${pouchProducts[index]['name']}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              // ⚙️ Firestore Simulation: Delete document from 'Pouchproducts'
              // final docId = pouchProducts[index]['firestoreId'];
              // if (docId != null) {
              //   FirebaseFirestore.instance.collection('Pouchproducts').doc(docId).delete();
              // }
              
              setState(() {
                pouchProducts.removeAt(index);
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
      body: pouchProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 80, color: _primaryColor.withOpacity(0.5)),
                  const SizedBox(height: 10),
                  const Text(
                    'No pouch products recorded yet.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pouchProducts.length,
              itemBuilder: (context, index) {
                final product = pouchProducts[index];
                final stockLevel = int.tryParse(product['stock'] ?? '0') ?? 0;
                Color stockColor = stockLevel > 1000
                    ? Colors.green
                    : stockLevel > 500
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
        tooltip: 'Add New Pouch Product',
      ),
    );
  }
}
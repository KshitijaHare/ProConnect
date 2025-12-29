import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:procopy/features/company%20dashboard/products/dhoop.dart';
import 'package:procopy/features/company%20dashboard/products/pouch.dart';
import 'package:procopy/features/company%20dashboard/products/incense_stick.dart';
import 'package:procopy/features/company%20dashboard/products/zipper.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _productsdata = [];
  bool _isLoading = true;

  final List<String> _categories = ['Box', 'Pouch', 'Zipper', 'Dhoop Stick'];

  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;

  static const Color _primaryColor = Color(0xFF00838F);

  @override
  void initState() {
    super.initState();
    fetchData();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeInAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _controller.forward();
  }

  Future<void> fetchData() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection("ProductsData").get();

      final loadedProducts =
          snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'id': doc.id,
              'name': data['Product_Name'] ?? '',
              'stock': data['Stock'] ?? '0',
              'price': data['Price'] ?? '0',
              'category': data['Category'] ?? '',
              'imageUrl': data['ImageUrl'] ?? '',
              'productId': data['ProductId'] ?? '',
            };
          }).toList();

      setState(() {
        _productsdata = loadedProducts;
        _isLoading = false;
      });
    } catch (e) {
      log("Error fetching products: $e");
      setState(() => _isLoading = false);
    }
  }

  void _onTapProduct(String productCategory) {
    switch (productCategory) {
      case 'Box':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BoxPackingScreen(category: 'Box')),
        );
        break;
      case 'Pouch':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PouchScreen(category: 'Pouch')),
        );
        break;
      case 'Zipper':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ZipperScreen(category: 'Zipper')),
        );
        break;
      case 'Dhoop Stick':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DhoopSticks(category: 'Dhoop Stick'),
          ),
        );
        break;
    }
  }

  Future<void> _addProduct() async {
    final nameController = TextEditingController();
    final stockController = TextEditingController();
    final priceController = TextEditingController();
    final imageUrlController = TextEditingController();
    final idController = TextEditingController();
    String? selectedCategory = _categories.first;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Add New Product',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(nameController, 'Product Name'),
                    _buildTextField(
                      stockController,
                      'Stock',
                      keyboardType: TextInputType.number,
                    ),
                    _buildTextField(
                      priceController,
                      'Price (₹)',
                      keyboardType: TextInputType.number,
                    ),
                    _buildTextField(
                      idController,
                      'Product ID',
                      keyboardType: TextInputType.number,
                    ),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items:
                          _categories
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => setState(() => selectedCategory = value),
                    ),
                    _buildTextField(imageUrlController, 'Image URL (optional)'),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (nameController.text.isEmpty ||
                            stockController.text.isEmpty ||
                            priceController.text.isEmpty ||
                            idController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please fill all required fields'),
                            ),
                          );
                          return;
                        }

                        final data = {
                          "Product_Name": nameController.text,
                          "Stock": stockController.text,
                          "Price": priceController.text,
                          "ProductId": idController.text,
                          "Category": selectedCategory,
                          "ImageUrl": imageUrlController.text,
                        };

                        await FirebaseFirestore.instance
                            .collection("ProductsData")
                            .doc(idController.text)
                            .set(data);

                        Navigator.pop(context);
                        await fetchData();
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Add Product'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _editProductDialog(Map<String, dynamic> product) async {
    final nameController = TextEditingController(text: product['name']);
    final stockController = TextEditingController(text: product['stock']);
    final priceController = TextEditingController(text: product['price']);
    final idController = TextEditingController(text: product['productId']);
    final imageUrlController = TextEditingController(text: product['imageUrl']);
    String? selectedCategory = product['category'];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Text(
                      'Edit Product',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(nameController, 'Product Name'),
                    _buildTextField(stockController, 'Stock'),
                    _buildTextField(priceController, 'Price (₹)'),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Category'),
                      value: selectedCategory,
                      items:
                          _categories
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => setState(() => selectedCategory = value),
                    ),
                    _buildTextField(imageUrlController, 'Image URL'),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('ProductsData')
                            .doc(product['id'])
                            .update({
                              "Product_Name": nameController.text,
                              "Stock": stockController.text,
                              "Price": priceController.text,
                              "Category": selectedCategory,
                              "ImageUrl": imageUrlController.text,
                            });
                        Navigator.pop(context);
                        await fetchData();
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Save Changes'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(String productId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Delete Product"),
            content: const Text(
              "Are you sure you want to delete this product?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text("Delete"),
              ),
            ],
          ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('ProductsData')
          .doc(productId)
          .delete();
      await fetchData();
    }
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _primaryColor, width: 1.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0097A7), Color(0xFF004D40)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeInAnimation,
          child:
              _isLoading
                  ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                  : _productsdata.isEmpty
                  ? const Center(
                    child: Text(
                      'No products found',
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                  : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
                    itemCount: _productsdata.length,
                    itemBuilder: (context, index) {
                      final product = _productsdata[index];
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 6,
                          shadowColor: _primaryColor.withOpacity(0.4),
                          child: ListTile(
                            leading: Hero(
                              tag: product['id'],
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:
                                    product['imageUrl'] != ''
                                        ? Image.network(
                                          product['imageUrl'],
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                        )
                                        : Container(
                                          width: 60,
                                          height: 60,
                                          color: _primaryColor.withOpacity(0.1),
                                          child: const Icon(
                                            Icons.inventory_2,
                                            color: _primaryColor,
                                          ),
                                        ),
                              ),
                            ),
                            title: Text(
                              product['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Category: ${product['category']}\n'
                              'Stock: ${product['stock']} | ₹${product['price']}',
                              style: const TextStyle(height: 1.4),
                            ),
                            onTap: () => _onTapProduct(product['category']),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _editProductDialog(product);
                                } else if (value == 'delete') {
                                  _confirmDelete(product['id']);
                                }
                              },
                              itemBuilder:
                                  (ctx) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        onPressed: _addProduct,
        tooltip: 'Add Product',
        child: const Icon(Icons.add),
      ),
    );
  }
}

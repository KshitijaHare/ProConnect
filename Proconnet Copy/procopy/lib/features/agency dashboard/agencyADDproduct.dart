import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/splash/salesman%20dashboard/overview/total_products_detail.dart';

class AgencyAddScreen extends StatefulWidget {
  const AgencyAddScreen({super.key});

  @override
  State<AgencyAddScreen> createState() => _AgencyAddScreenState();
}

class _AgencyAddScreenState extends State<AgencyAddScreen> {
  List<Map<String, dynamic>> incenseProducts = [];
  List<String> categories = [
    'Box Packing',
    'Pouch Packing',
    'Zipper Packing',
    'Dhoop Sticks',
  ];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  // ------------------- FETCH DATA -------------------
  void fetchData() async {
    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection("Agency_product").get();

    incenseProducts =
        snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return {
            'name': data['Product name'] ?? '',
            'desc': data['description'] ?? '',
            'image': data['image url'] ?? '',
            'catogery': data['catogery'] ?? '',
            'price': data['price'] ?? 0,
            'stock': data['stock'] ?? 0,
            'qty': 1,
          };
        }).toList();

    log("Fetched products: $incenseProducts");
    setState(() {});
  }

  // ------------------- ADD NOTIFICATION -------------------
  Future<void> addNotification({
    required String title,
    required String message,
    required String image,
  }) async {
    await FirebaseFirestore.instance
        .collection('AddProductsNotifications')
        .add({
          'title': title,
          'message': message,
          'image': image,
          'timestamp': DateTime.now(),
          'read': false,
        });
  }

  @override
  Widget build(BuildContext context) {
    // Group products by category
    final Map<String, List<Map<String, dynamic>>> groupedProducts = {};
    for (var product in incenseProducts) {
      final cat = product['catogery'] ?? 'Uncategorized';
      groupedProducts.putIfAbsent(cat, () => []);
      groupedProducts[cat]!.add(product);
    }

    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        title: const Text("  Product's List"),
        backgroundColor: const Color(0xFF00838F),
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
              groupedProducts.entries.map((entry) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF00838F),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildProductGrid(context, entry.value),
                    const SizedBox(height: 20),
                  ],
                );
              }).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00838F),
        onPressed: () => _showAddProductDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ------------------- PRODUCT GRID -------------------
  Widget _buildProductGrid(
    BuildContext context,
    List<Map<String, dynamic>> products,
  ) {
    return GridView.builder(
      key: ValueKey(products.length),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.25),
                blurRadius: 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => ProductDetailsPage(
                              name: product['name'],
                              image: product['image'],
                              description: product['desc'],
                            ),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Image.network(
                        product['image'],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder:
                            (context, error, stackTrace) =>
                                const Center(child: Icon(Icons.broken_image)),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Column(
                  children: [
                    Text(
                      product['name'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: const Color(0xFF00838F),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "₹${product['price']} • Stock: ${product['stock']}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showEditProductDialog(context, product),
                      icon: const Icon(Icons.edit, color: Colors.white),
                      label: const Text("Edit"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00838F),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(70, 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          incenseProducts.removeWhere(
                            (p) =>
                                p['name'] == product['name'] &&
                                p['catogery'] == product['catogery'],
                          );
                        });
                        FirebaseFirestore.instance
                            .collection("Agency_product")
                            .doc(product['name'])
                            .delete();

                        addNotification(
                          title: "Product Deleted",
                          message:
                              "Product '${product['name']}' was deleted from Agency products.",
                          image: product['image'],
                        );
                      },
                      icon: const Icon(Icons.delete, color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ------------------- ADD PRODUCT DIALOG -------------------
  void _showAddProductDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    final TextEditingController imageController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController stockController = TextEditingController();
    String selectedCategory = categories.first;

    showDialog(
      context: context,
      builder:
          (_) => StatefulBuilder(
            builder: (context, setDialogState) {
              return _buildProductDialog(
                title: "Add New Product",
                nameController: nameController,
                descController: descController,
                imageController: imageController,
                priceController: priceController,
                stockController: stockController,
                selectedCategory: selectedCategory,
                categories: categories,
                setDialogState: setDialogState,
                onSave: () async {
                  if (nameController.text.isNotEmpty &&
                      descController.text.isNotEmpty &&
                      imageController.text.isNotEmpty &&
                      priceController.text.isNotEmpty &&
                      stockController.text.isNotEmpty) {
                    Map<String, dynamic> data = {
                      "Product name": nameController.text,
                      "description": descController.text,
                      "catogery": selectedCategory,
                      "image url": imageController.text,
                      "price": double.tryParse(priceController.text) ?? 0,
                      "stock": int.tryParse(stockController.text) ?? 0,
                    };

                    await FirebaseFirestore.instance
                        .collection("Agency_product")
                        .doc(nameController.text)
                        .set(data);

                    await addNotification(
                      title: "New Product Added",
                      message:
                          "New product '${nameController.text}' added to Agency products.",
                      image: imageController.text,
                    );

                    setState(() {
                      incenseProducts.add({
                        'name': nameController.text,
                        'desc': descController.text,
                        'image': imageController.text,
                        'price': double.tryParse(priceController.text) ?? 0,
                        'stock': int.tryParse(stockController.text) ?? 0,
                        'qty': 1,
                        'catogery': selectedCategory,
                      });
                    });

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: const Color(0xFF00838F),
                        content: Text('Product added successfully!'),
                      ),
                    );
                  }
                },
              );
            },
          ),
    );
  }

  // ------------------- EDIT PRODUCT DIALOG -------------------
  void _showEditProductDialog(
    BuildContext context,
    Map<String, dynamic> product,
  ) {
    final TextEditingController nameController = TextEditingController(
      text: product['name'],
    );
    final TextEditingController descController = TextEditingController(
      text: product['desc'],
    );
    final TextEditingController imageController = TextEditingController(
      text: product['image'],
    );
    final TextEditingController priceController = TextEditingController(
      text: product['price'].toString(),
    );
    final TextEditingController stockController = TextEditingController(
      text: product['stock'].toString(),
    );
    String selectedCategory = product['catogery'];

    showDialog(
      context: context,
      builder:
          (_) => StatefulBuilder(
            builder: (context, setDialogState) {
              return _buildProductDialog(
                title: "Edit Product",
                nameController: nameController,
                descController: descController,
                imageController: imageController,
                priceController: priceController,
                stockController: stockController,
                selectedCategory: selectedCategory,
                categories: categories,
                setDialogState: setDialogState,
                onSave: () async {
                  Map<String, dynamic> updatedData = {
                    "Product name": nameController.text,
                    "description": descController.text,
                    "catogery": selectedCategory,
                    "image url": imageController.text,
                    "price": double.tryParse(priceController.text) ?? 0,
                    "stock": int.tryParse(stockController.text) ?? 0,
                  };

                  await FirebaseFirestore.instance
                      .collection("Agency_product")
                      .doc(product['name'])
                      .update(updatedData);

                  await addNotification(
                    title: "Product Updated",
                    message:
                        "Product '${product['name']}' details were updated successfully.",
                    image: imageController.text,
                  );

                  setState(() {
                    final index = incenseProducts.indexWhere(
                      (p) => p['name'] == product['name'],
                    );
                    if (index != -1) incenseProducts[index] = updatedData;
                  });

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: const Color(0xFF00838F),
                      content: Text('Product updated successfully!'),
                    ),
                  );
                },
              );
            },
          ),
    );
  }

  // ------------------- REUSABLE DIALOG BUILDER -------------------
  Widget _buildProductDialog({
    required String title,
    required TextEditingController nameController,
    required TextEditingController descController,
    required TextEditingController imageController,
    required TextEditingController priceController,
    required TextEditingController stockController,
    required String selectedCategory,
    required List<String> categories,
    required void Function(void Function()) setDialogState,
    required VoidCallback onSave,
  }) {
    return AlertDialog(
      backgroundColor: Colors.cyan.shade50,
      title: Text(
        title,
        style: const TextStyle(
          color: const Color(0xFF00838F),
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedCategory,
              items:
                  categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
              onChanged: (val) => setDialogState(() => selectedCategory = val!),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            TextField(
              controller: imageController,
              decoration: const InputDecoration(labelText: "Image URL"),
            ),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Price (₹)"),
            ),
            TextField(
              controller: stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Stock Quantity"),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
          onPressed: onSave,
          child: const Text("Save"),
        ),
      ],
    );
  }
}

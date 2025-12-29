import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/splash/salesman%20dashboard/overview/total_products_detail.dart';

// --- ENHANCEMENTS START ---
// 1. Defined a constant for the dark cyan color.
const Color kDarkCyan = Color(0xFF008080);

// 2. Used a new widget for a clean, animated loading indicator.
class ShimmerLoadingTile extends StatelessWidget {
  const ShimmerLoadingTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                // topRight: Radius:ular(18),
              ),
              child: Container(
                color: Colors.white24, // Shimmer effect background
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Container(
                  height: 14,
                  width: double.infinity,
                  color: Colors.white38,
                  margin: const EdgeInsets.only(bottom: 4),
                ),
                Container(height: 12, width: 60, color: Colors.white38),
              ],
            ),
          ),
          // Placeholder for the removed quantity/delete area
          Container(
            height: 36,
            color: Colors.transparent,
            margin: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
          ),
        ],
      ),
    );
  }
}
// --- ENHANCEMENTS END ---

class TotalProductsScreen extends StatefulWidget {
  const TotalProductsScreen({super.key});

  @override
  State<TotalProductsScreen> createState() => _TotalProductsScreenState();
}

class _TotalProductsScreenState extends State<TotalProductsScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> incenseProducts = [];
  List<String> categories = [
    'Box Packing',
    'Pouch Packing',
    'Zipper Packing',
    'Dhoop Sticks',
  ];
  bool _isLoading = true;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
    fetchData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // 🔹 Add notification to Firestore (FUNCTIONALITY KEPT AS IS)
  Future<void> addNotification({
    required String title,
    required String message,
    required String price,
    required String image,
  }) async {
    await FirebaseFirestore.instance
        .collection('AddProductsNotifications')
        .add({
          'title': title,
          'message': message,
          'price': price,
          'image': image,
          'timestamp': DateTime.now(),
          'read': false,
        });
  }

  // 🔹 Fetch product data (FUNCTIONALITY KEPT AS IS)
  void fetchData() async {
    setState(() {
      _isLoading = true;
    });
    await Future.delayed(const Duration(milliseconds: 500));

    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection("Salesman_product").get();

    incenseProducts =
        snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return {
            'name': data['Product name'] ?? 'No Name',
            'desc': data['description'] ?? 'No Description',
            'price': data['price'] ?? '0.00',
            'image': data['image url'] ?? '',
            'catogery': data['catogery'] ?? 'Uncategorized',
            'qty': 1,
          };
        }).toList();

    log("Fetched products: $incenseProducts");
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, List<Map<String, dynamic>>> groupedProducts = {};
    for (var product in incenseProducts) {
      final cat = product['catogery'] ?? 'Uncategorized';
      groupedProducts.putIfAbsent(cat, () => []);
      groupedProducts[cat]!.add(product);
    }

    return Scaffold(
      appBar: _buildAppBar(context),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kDarkCyan, Color(0xFF004d4d)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child:
                    _isLoading
                        ? _buildLoadingState()
                        : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children:
                              groupedProducts.entries.map((entry) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8.0,
                                      ),
                                      child: Text(
                                        entry.key,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          shadows: [
                                            Shadow(
                                              blurRadius: 4.0,
                                              color: Colors.black45,
                                              offset: Offset(1.0, 1.0),
                                            ),
                                          ],
                                        ),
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
            ),
          ],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: Tween<double>(
          begin: 0.9,
          end: 1.1,
        ).animate(_animationController),
        child: FloatingActionButton.extended(
          label: const Text(
            'Add Product',
            style: TextStyle(color: kDarkCyan, fontWeight: FontWeight.bold),
          ),
          icon: const Icon(Icons.add_circle, color: kDarkCyan),
          backgroundColor: Colors.white,
          onPressed: () => _showAddProductDialog(context),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kDarkCyan, Color(0xFF004d4d)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      title: const Text(
        'Incense Product Dashboard',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      elevation: 0,
    );
  }

  // Loading State Widget with Shimmer Effect (FUNCTIONALITY KEPT AS IS)
  Widget _buildLoadingState() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => const ShimmerLoadingTile(),
    );
  }

  // 🔹 Product Grid (DESCRIPTION TEXT REMOVED)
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
        // Adjusted Aspect Ratio back to 0.85 as text is removed
        childAspectRatio: 0.85,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Hero(
          tag: 'product-${product['name']}',
          child: Container(
            // --- ATTRACTIVE CONTAINER STYLING ---
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: kDarkCyan.withOpacity(0.4),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            // ------------------------------------
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // *** 1. Image Container (flex: 3) ***
                Expanded(
                  flex: 3,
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
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: Container(
                        color: Colors.grey.shade100,
                        child: Image.network(
                          product['image'],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                color: kDarkCyan,
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress.cumulativeProgress /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                              ),
                            );
                          },
                          errorBuilder:
                              (context, error, stackTrace) => const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
                // **********************************

                // 🔹 Adjusted Info Section (flex: 1)
                // Reduced flex from 2 to 1 to give more space to the image
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      // --- Name, Price, and Delete Button in a Row ---
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 3.1,
                          left: 8.0,
                          right: 8.0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Name and Price (Takes up maximum available space)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product['name'],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: kDarkCyan,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "₹ ${product['price']}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // 2. Delete Button
                            Tooltip(
                              message: 'Delete Product',
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () async {
                                  // Delete logic remains the same
                                  await FirebaseFirestore.instance
                                      .collection("Salesman_product")
                                      .doc(product['name'])
                                      .delete();

                                  await addNotification(
                                    title: "Product Deleted",
                                    message:
                                        "Product '${product['name']}' was deleted.",
                                    price:
                                        "Product '${product['price']}' was deleted",
                                    image: product['image'],
                                  );

                                  setState(() {
                                    incenseProducts.remove(product);
                                  });
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: Colors.red.shade700,
                                        content: Text(
                                          "Product '${product['name']}' deleted.",
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(
                                  Icons.delete_forever,
                                  color: Colors.red,
                                  size: 24,
                                ),
                                splashRadius: 20,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ----------------------------------------------------

                      // The description text block was removed from here.
                      const Spacer(), // Use Spacer to push content to the top/bottom if necessary
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 🔹 Add Product Dialog (FUNCTIONALITY KEPT AS IS)
  void _showAddProductDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController imageController = TextEditingController();
    String selectedCategory = categories.first;

    showDialog(
      context: context,
      builder:
          (_) => StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: const Row(
                  children: [
                    Icon(Icons.new_releases, color: kDarkCyan),
                    SizedBox(width: 10),
                    Text(
                      "Add New Product",
                      style: TextStyle(
                        color: kDarkCyan,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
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
                                  (cat) => DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (val) =>
                                setDialogState(() => selectedCategory = val!),
                        decoration: _inputDecoration.copyWith(
                          labelText: 'Category',
                          prefixIcon: const Icon(
                            Icons.category,
                            color: kDarkCyan,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: nameController,
                        decoration: _inputDecoration.copyWith(
                          labelText: "Product Name",
                          prefixIcon: const Icon(
                            Icons.shopping_bag,
                            color: kDarkCyan,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: descController,
                        decoration: _inputDecoration.copyWith(
                          labelText: "Description",
                          prefixIcon: const Icon(
                            Icons.description,
                            color: kDarkCyan,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration.copyWith(
                          labelText: "Price",
                          prefixIcon: const Icon(
                            Icons.attach_money,
                            color: kDarkCyan,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: imageController,
                        decoration: _inputDecoration.copyWith(
                          labelText: "Image URL",
                          prefixIcon: const Icon(Icons.image, color: kDarkCyan),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kDarkCyan,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 4,
                    ),
                    onPressed: () async {
                      if (nameController.text.isNotEmpty &&
                          descController.text.isNotEmpty &&
                          priceController.text.isNotEmpty &&
                          imageController.text.isNotEmpty) {
                        Map<String, dynamic> data = {
                          "Product name": nameController.text,
                          "description": descController.text,
                          "catogery": selectedCategory,
                          "price": priceController.text,
                          "image url": imageController.text,
                        };

                        await FirebaseFirestore.instance
                            .collection("Salesman_product")
                            .doc(nameController.text)
                            .set(data);

                        await addNotification(
                          title: "Product Added",
                          message:
                              "New product '${nameController.text}' added successfully.",
                          price: priceController.text,
                          image: imageController.text,
                        );

                        setState(() {
                          incenseProducts.add({
                            'name': nameController.text,
                            'desc': descController.text,
                            'image': imageController.text,
                            'price': priceController.text,
                            'qty': 1,
                            'catogery': selectedCategory,
                          });
                        });

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: kDarkCyan,
                              content: Text('Product added successfully!'),
                            ),
                          );
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Colors.red,
                              content: Text('Please fill all fields!'),
                            ),
                          );
                        }
                      }
                    },
                    child: const Text("Add Product"),
                  ),
                ],
              );
            },
          ),
    );
  }

  final InputDecoration _inputDecoration = const InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: kDarkCyan, width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: kDarkCyan, width: 1.0),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: kDarkCyan, width: 2.0),
    ),
    labelStyle: TextStyle(color: Colors.black54),
    contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
  );
}

extension on ImageChunkEvent {
  get cumulativeProgress => null;
}

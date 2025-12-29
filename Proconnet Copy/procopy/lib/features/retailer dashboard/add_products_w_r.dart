import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:procopy/features/retailer%20dashboard/retailer_model.dart';

class RetailerAddProductPage extends StatefulWidget {
  const RetailerAddProductPage({super.key, required this.products});
  final List products;

  @override
  State<RetailerAddProductPage> createState() => _RetailerAddProductPageState();
}

class _RetailerAddProductPageState extends State<RetailerAddProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController();
  final _imgController = TextEditingController();
  final _descriptionController = TextEditingController();

  Future<void> _saveProduct() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _categoryController.text.isEmpty ||
        _imgController.text.isEmpty ||
        _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    } else {
      Map<String, dynamic> data = {
        "Product name": _nameController.text,
        "price": _priceController.text,
        "catogery": _categoryController.text,

        "description": _descriptionController.text,
        "image url": _imgController.text,
      };

      await FirebaseFirestore.instance
          .collection("RetailerAddProduct")
          .doc("${_nameController.text}")
          .set(data);
    }
    final product = ProductModel(
      name: _nameController.text,
      price: double.tryParse(_priceController.text) ?? 0.0,
      category: _categoryController.text,
      description: _descriptionController.text,
      imageUrl: _imgController.text,
    );

    setState(() {
      productList.add(product); // ✅ Adds to global product list
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("✅ Product Added")));

    Navigator.pop(context); // Return to RetailerProductsPage
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Product"),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _categoryController,
              decoration: const InputDecoration(labelText: "Category"),
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            TextField(
              controller: _imgController,
              decoration: const InputDecoration(labelText: "Img url"),
            ),
            const SizedBox(height: 20),

            // ✅ Image Picker UI
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _saveProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 30,
                ),
              ),
              icon: const Icon(Icons.save),
              label: const Text("Save Product"),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class WholesalerAddProductPage extends StatefulWidget {
  const WholesalerAddProductPage({super.key, required this.products});
  final List products;

  @override
  State<WholesalerAddProductPage> createState() =>
      _WholesalerAddProductPageState();
}

class _WholesalerAddProductPageState extends State<WholesalerAddProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imgController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;

  /// 🔹 Pick image from gallery
  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
      _imgController.text = picked.path;
    }
  }

  /// 🔹 Save product + add notification
  Future<void> _saveProduct() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _categoryController.text.isEmpty ||
        _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "⚠️ Please fill all fields",
            style: TextStyle(backgroundColor: Colors.red),
          ),
        ),
      );
      return;
    }

    try {
      final now = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

      // 🔹 Save product to Firestore
      await FirebaseFirestore.instance
          .collection("WholesalerData")
          .doc(_nameController.text)
          .set({
            "Product name": _nameController.text,
            "price": _priceController.text,
            "category": _categoryController.text,
            "description": _descriptionController.text,
            "image url": _imgController.text,
            "createdAt": now,
          });

      // 🔹 Send notification
      await FirebaseFirestore.instance.collection("notifications").add({
        "sender": "Wholesaler",
        "title": "New Product Added",
        "description":
            "A new product '${_nameController.text}' has been added successfully.",
        "imageUrl": _imgController.text,
        "date": DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "✅ Product Added & Notification Sent",
            style: TextStyle(backgroundColor: Colors.green),
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      log("Error adding product: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "❌ Error adding product",
            style: TextStyle(backgroundColor: Colors.red),
          ),
        ),
      );
    }
  }

  /// 🔹 Delete product + add notification
  Future<void> _deleteProduct(String productName) async {
    try {
      final now = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

      await FirebaseFirestore.instance
          .collection("WholesalerData")
          .doc(productName)
          .delete();

      // 🔹 Add delete notification
      await FirebaseFirestore.instance.collection("notifications").add({
        "sender": "Wholesaler",
        "title": "Product Deleted",
        "description": "Product '$productName' has been deleted.",
        "imageUrl": "",
        "date": DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "🗑️ Product '$productName' deleted",
            style: TextStyle(backgroundColor: Colors.red),
          ),
        ),
      );

      // clear inputs
      _nameController.clear();
      _priceController.clear();
      _categoryController.clear();
      _descriptionController.clear();
      _imgController.clear();
      setState(() => _selectedImage = null);
    } catch (e) {
      log("Error deleting product: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "❌ Error deleting product",
            style: TextStyle(backgroundColor: Colors.red),
          ),
        ),
      );
    }
  }

  /// 🔹 Confirm delete dialog
  void _confirmDelete() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Enter product name to delete",
            style: TextStyle(backgroundColor: Colors.red),
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Confirm Delete"),
            content: Text(
              "Are you sure you want to delete '${_nameController.text}'?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _deleteProduct(_nameController.text);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text("Delete"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Product"),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🔹 Image picker preview
            GestureDetector(
              onTap: _pickImage,
              child:
                  _selectedImage != null
                      ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _selectedImage!,
                          width: 140,
                          height: 140,
                          fit: BoxFit.cover,
                        ),
                      )
                      : Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.cyan.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
            ),
            const SizedBox(height: 16),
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
              maxLines: 2,
            ),
            TextField(
              controller: _imgController,
              decoration: const InputDecoration(
                labelText: "Image URL (optional)",
              ),
            ),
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

import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:procopy/features/splash/supplay_chain.dart';

class RetailerSignUpPage extends StatefulWidget {
  const RetailerSignUpPage({super.key});

  @override
  State<RetailerSignUpPage> createState() => _RetailerSignUpPageState();
}

class _RetailerSignUpPageState extends State<RetailerSignUpPage> {
  final _formKey = GlobalKey<FormState>();

  // 🔹 Controllers
  final TextEditingController _retailerNameController = TextEditingController();
  final TextEditingController _retailerEmailController =
      TextEditingController();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _businessTypeController = TextEditingController();
  final TextEditingController _licenseController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  File? _profileImage;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  void dispose() {
    _retailerNameController.dispose();
    _retailerEmailController.dispose();
    _shopNameController.dispose();
    _addressController.dispose();
    _phoneNumberController.dispose();
    _businessTypeController.dispose();
    _licenseController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // 📸 Pick Profile Image
  Future<void> _pickProfileImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  void showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ✅ Sign Up Function
  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _confirmPasswordController.text) {
        showSnackBar('Passwords do not match!');
        return;
      }

      if (_profileImage == null) {
        showSnackBar('Please add a profile photo!');
        return;
      }

      try {
        // 🔹 Create Firebase Auth User
        UserCredential userCredential = await _firebaseAuth
            .createUserWithEmailAndPassword(
              email: _retailerEmailController.text.trim(),
              password: _passwordController.text.trim(),
            );

        // 🔹 Prepare Data for Firestore
        Map<String, dynamic> data = {
          "uid": userCredential.user!.uid,
          "name": _retailerNameController.text.trim(),
          "email": _retailerEmailController.text.trim(),
          "shop_name": _shopNameController.text.trim(),
          "address": _addressController.text.trim(),
          "phone_number": _phoneNumberController.text.trim(),
          "business_type": _businessTypeController.text.trim(),
          "license_no": _licenseController.text.trim(),
          "profile_photo_path": _profileImage?.path,
          "created_at": FieldValue.serverTimestamp(),
        };

        // 🔹 Save Data to Firestore
        await FirebaseFirestore.instance
            .collection("RetailerSignin")
            .doc(userCredential.user!.uid)
            .set(data);

        showSnackBar(
          "Signup successful! Welcome ${_retailerNameController.text}",
        );

        // Clear Fields
        _retailerNameController.clear();
        _retailerEmailController.clear();
        _shopNameController.clear();
        _addressController.clear();
        _phoneNumberController.clear();
        _businessTypeController.clear();
        _licenseController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();
      } on FirebaseAuthException catch (e) {
        showSnackBar("Signup failed: ${e.message}");
      } catch (e) {
        showSnackBar("Error: $e");
      }
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ProLoginPage(),
      ), // or SupplyChainLoginPage()
    );
  }

  // 🧱 Common TextField Widget
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // 🧱 Build UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Retailer Sign Up'),
        backgroundColor: const Color(0xFF00838F),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // 👤 Profile Photo
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.deepPurple.shade100,
                      backgroundImage:
                          _profileImage != null
                              ? FileImage(_profileImage!)
                              : null,
                      child:
                          _profileImage == null
                              ? const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.cyan,
                              )
                              : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 4,
                      child: InkWell(
                        onTap: _pickProfileImage,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: const Color(0xFF00838F),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              _buildTextField(
                label: 'Retailer Name',
                controller: _retailerNameController,
              ),
              _buildTextField(
                label: 'Email',
                controller: _retailerEmailController,
                keyboardType: TextInputType.emailAddress,
              ),
              _buildTextField(
                label: 'Shop Name',
                controller: _shopNameController,
              ),
              _buildTextField(label: 'Address', controller: _addressController),
              _buildTextField(
                label: 'Phone Number',
                controller: _phoneNumberController,
                keyboardType: TextInputType.phone,
              ),
              _buildTextField(
                label: 'Business Type',
                controller: _businessTypeController,
              ),
              _buildTextField(
                label: 'License Number',
                controller: _licenseController,
              ),
              _buildTextField(
                label: 'Password',
                controller: _passwordController,
                isPassword: true,
              ),
              _buildTextField(
                label: 'Confirm Password',
                controller: _confirmPasswordController,
                isPassword: true,
              ),

              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: _signUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Register',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/splash/supplay_chain.dart';

class WholeSalerSignUpPage extends StatefulWidget {
  const WholeSalerSignUpPage({super.key});

  @override
  State<WholeSalerSignUpPage> createState() => _WholeSalerSignUpPageState();
}

class _WholeSalerSignUpPageState extends State<WholeSalerSignUpPage> {
  final _formKey = GlobalKey<FormState>();

  // 🔹 Controllers
  final TextEditingController _wholesalerNameController =
      TextEditingController();
  final TextEditingController _WholeSalerEmailcontroller =
      TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _businessTypeController = TextEditingController();
  final TextEditingController _licenseController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _wholesalerNameController.dispose();
    _WholeSalerEmailcontroller.dispose();
    _companyNameController.dispose();
    _addressController.dispose();
    _phoneNumberController.dispose();
    _businessTypeController.dispose();
    _licenseController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // ✅ Sign Up function
  void _signUp() {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match!')),
        );
        return;
      }

      print('Wholesaler Name: ${_wholesalerNameController.text}');
      print("_WholeSaler Email: ${_WholeSalerEmailcontroller.text}");
      print('Company Name: ${_companyNameController.text}');
      print('Address: ${_addressController.text}');
      print('Phone Number: ${_phoneNumberController.text}');
      print('Business Type: ${_businessTypeController.text}');
      print('License: ${_licenseController.text}');
      print('Password: ${_passwordController.text}');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wholesaler Registered Successfully!')),
      );
    }
  }

  // 🧱 Common TextField Widget
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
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
        title: const Text('Wholesaler Sign Up'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(
                label: 'Wholesaler Name',
                controller: _wholesalerNameController,
              ),
              _buildTextField(
                label: 'Wholesaler Email',
                controller: _WholeSalerEmailcontroller,
              ),
              _buildTextField(
                label: 'Company Name',
                controller: _companyNameController,
              ),
              _buildTextField(label: 'Address', controller: _addressController),
              _buildTextField(
                label: 'Phone Number',
                controller: _phoneNumberController,
              ),
              _buildTextField(
                label: 'Business Type',
                controller: _businessTypeController,
              ),
              _buildTextField(
                label: 'Add Documents - Licence',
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
                onPressed: () async {
                  String username = _WholeSalerEmailcontroller.text.trim();
                  String password = _passwordController.text.trim();

                  if (username.isNotEmpty && password.isNotEmpty) {
                    try {
                      UserCredential userCredential = await _firebaseAuth
                          .createUserWithEmailAndPassword(
                            email: username,
                            password: password,
                          );

                      log(username);
                      log(userCredential.user!.uid);
                      showSnackBar(
                        "Signup successful! Welcome ${userCredential.user!.email}",
                      );
                    } on FirebaseAuthException catch (e) {
                      showSnackBar("Signup failed: ${e.message}");
                    }
                    if (_wholesalerNameController.text.isNotEmpty &&
                        _WholeSalerEmailcontroller.text.isNotEmpty &&
                        _companyNameController.text.isNotEmpty &&
                        _addressController.text.isNotEmpty &&
                        _phoneNumberController.text.isNotEmpty &&
                        _businessTypeController.text.isNotEmpty &&
                        _licenseController.text.isNotEmpty &&
                        _passwordController.text.isNotEmpty &&
                        _confirmPasswordController.text.isNotEmpty) {
                      log(
                        "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++",
                      );
                      Map<String, dynamic> data = {
                        "Wholesaler name": _wholesalerNameController.text,
                        "Wholesaler email": _WholeSalerEmailcontroller.text,
                        "Company name": _companyNameController.text,
                        "Wholesaler address number": _addressController.text,
                        "Wholesaler phone number": _phoneNumberController.text,
                        "Bussiness Type": _businessTypeController.text,
                        "License Number": _licenseController.text,
                        "Password": _passwordController.text,
                        "Confirm Password": _confirmPasswordController.text,
                      };

                      await FirebaseFirestore.instance
                          .collection("WholesalerSignin")
                          .doc("${_WholeSalerEmailcontroller.text}")
                          .set(data);
                      // log("data fetched: ${res.data()}");
                      // log("doc id: ${res.id}");

                      _wholesalerNameController.clear();
                      _WholeSalerEmailcontroller.clear();
                      _companyNameController.clear();
                      _addressController.clear();
                      _businessTypeController.clear();
                      _phoneNumberController.clear();
                      _licenseController.clear();
                      _passwordController.clear();
                      _confirmPasswordController.clear();

                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ProLoginPage()),
                      );

                      setState(() {});
                      log("data added for: ${_WholeSalerEmailcontroller.text}");
                    }
                  } else {
                    showSnackBar("Please enter Username and Password");
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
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

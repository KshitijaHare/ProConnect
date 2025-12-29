import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/splash/supplay_chain.dart';

class AgencySignUpPage extends StatefulWidget {
  const AgencySignUpPage({super.key});

  @override
  State<AgencySignUpPage> createState() => _AgencySignUpPageState();
}

class _AgencySignUpPageState extends State<AgencySignUpPage> {
  // List AgencySignin = [];

  // void initState() {
  //   super.initState();
  //   fetchData();
  // }

  // void fetchData() async {
  //   QuerySnapshot docSnapshot =
  //       await FirebaseFirestore.instance.collection("AgencySignin").get();
  //   log(docSnapshot.toString());

  //   AgencySignin = docSnapshot.docs;

  //   log("AgencySignin : $AgencySignin");
  //   setState(() {});
  // }

  final _formKey = GlobalKey<FormState>();

  // List _AgencyType = [];

  // 🧩 Controllers
  final TextEditingController _agencyNameController = TextEditingController();
  final TextEditingController _agencyEmailController = TextEditingController();
  final TextEditingController _agencyAddressController =
      TextEditingController();
  final TextEditingController _agencyPhoneNumberController =
      TextEditingController();
  final TextEditingController _businessTypeController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _bankDetailsController = TextEditingController();
  final TextEditingController _licenseController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // ✅ Dispose controllers to free memory
  @override
  void dispose() {
    _agencyNameController.dispose();
    _agencyEmailController.dispose();
    _agencyAddressController.dispose();
    _agencyPhoneNumberController.dispose();
    _businessTypeController.dispose();
    _gstController.dispose();
    _bankDetailsController.dispose();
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

  void _signUp() {
    if (_formKey.currentState!.validate()) {
      // For now, just print entered values (you can connect Firebase later)
      print('Agency Name: ${_agencyNameController.text}');
      print('Email: ${_agencyEmailController.text}');
      print('Address: ${_agencyAddressController.text}');
      print('Number: ${_agencyPhoneNumberController.text}');
      print('Business Type: ${_businessTypeController.text}');
      print('GST: ${_gstController.text}');
      print('Bank Details: ${_bankDetailsController.text}');
      print('License: ${_licenseController.text}');
      print('Password: ${_passwordController.text}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agency Registered Successfully!')),
      );
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isPassword = false,
    bool optional = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        validator: (value) {
          if (!optional && (value == null || value.isEmpty)) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agency Sign Up'),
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
                label: 'Agency Name',
                controller: _agencyNameController,
              ),
              _buildTextField(
                label: 'Agency Email',
                controller: _agencyEmailController,
              ),
              _buildTextField(
                label: 'Agency Address',
                controller: _agencyAddressController,
              ),
              _buildTextField(
                label: 'Agency Phone Number',
                controller: _agencyPhoneNumberController,
              ),
              _buildTextField(
                label: 'Business Type',
                controller: _businessTypeController,
              ),
              _buildTextField(
                label: 'GST (Optional)',
                controller: _gstController,
                optional: true,
              ),
              _buildTextField(
                label: 'Bank Details',
                controller: _bankDetailsController,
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
                  String username = _agencyEmailController.text.trim();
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
                  } else {
                    showSnackBar("Please enter Username and Password");
                  }

                  if (_agencyNameController.text.isNotEmpty &&
                      _agencyEmailController.text.isNotEmpty &&
                      _agencyAddressController.text.isNotEmpty &&
                      _agencyPhoneNumberController.text.isNotEmpty &&
                      _businessTypeController.text.isNotEmpty &&
                      _gstController.text.isNotEmpty &&
                      _bankDetailsController.text.isNotEmpty &&
                      _licenseController.text.isNotEmpty &&
                      _passwordController.text.isNotEmpty &&
                      _confirmPasswordController.text.isNotEmpty) {
                    Map<String, dynamic> data = {
                      "name": _agencyNameController.text,
                      "Email": _agencyEmailController.text,
                      "Address": _agencyAddressController.text,
                      "Phone Number": _agencyPhoneNumberController.text,
                      "Bussiness Type": _businessTypeController.text,
                      "GST Number": _gstController.text,
                      "IFSC code": _bankDetailsController.text,
                      "License": _licenseController.text,
                      "Password Controller": _passwordController.text,
                      "Confirm Password": _confirmPasswordController.text,
                    };

                    await FirebaseFirestore.instance
                        .collection("AgencySignin")
                        .doc("${_agencyEmailController.text}")
                        .set(data);
                    // log("data fetched: ${res.data()}");
                    // log("doc id: ${res.id}");

                    _agencyNameController.clear();
                    _agencyEmailController.clear();
                    _agencyAddressController.clear();
                    _agencyPhoneNumberController.clear();
                    _businessTypeController.clear();
                    _gstController.clear();
                    _bankDetailsController.clear();
                    _licenseController.clear();
                    _passwordController.clear();
                    _confirmPasswordController.clear();

                    setState(() {});
                    log("data added for: ${_agencyEmailController.text}");
                  }

                  // _AgencyType.add(AgencySignin);

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => ProLoginPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Sign Up',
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

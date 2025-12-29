import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class TransporterSignUpPage extends StatefulWidget {
  const TransporterSignUpPage({super.key});

  @override
  State<TransporterSignUpPage> createState() => _TransporterSignUpPageState();
}

class _TransporterSignUpPageState extends State<TransporterSignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  File? _profileImage;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController truckController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  void _signUp() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Transporter Registered Successfully!")),
      );
      // 🔹 Later: Connect to Firebase Auth + Firestore here.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.cyan[600],
        title: const Text("Transporter Sign Up"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 🔹 Profile Image
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.cyan[100],
                  backgroundImage:
                      _profileImage != null ? FileImage(_profileImage!) : null,
                  child: _profileImage == null
                      ? Icon(Icons.camera_alt,
                          size: 40, color: Colors.cyan[700])
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              // 🔹 Name
              _buildTextField(nameController, "Full Name", Icons.person),
              const SizedBox(height: 10),

              // 🔹 Email
              _buildTextField(emailController, "Email", Icons.email,
                  inputType: TextInputType.emailAddress),
              const SizedBox(height: 10),

              // 🔹 Phone
              _buildTextField(phoneController, "Phone Number", Icons.phone,
                  inputType: TextInputType.phone),
              const SizedBox(height: 10),

              // 🔹 Truck Number
              _buildTextField(truckController, "Truck Number", Icons.local_shipping),
              const SizedBox(height: 10),

              // 🔹 Transport Company
              _buildTextField(companyController, "Transport Company Name",
                  Icons.business),
              const SizedBox(height: 10),

              // 🔹 Password
              _buildTextField(passwordController, "Password", Icons.lock,
                  isPassword: true),
              const SizedBox(height: 25),

              // 🔹 Sign Up Button
              ElevatedButton.icon(
                onPressed: _signUp,
                icon: const Icon(Icons.person_add),
                label: const Text("Sign Up"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan[600],
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // 🔹 Login Redirect
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Already have an account? Login"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Reusable TextField Builder
  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {bool isPassword = false, TextInputType inputType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType,
      obscureText: isPassword,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.cyan[700]),
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.cyan.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.cyan.shade200),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return "Please enter $label";
        return null;
      },
    );
  }
}
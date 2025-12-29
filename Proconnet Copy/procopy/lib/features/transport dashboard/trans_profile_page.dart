import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class TransporterProfilePage extends StatefulWidget {
  const TransporterProfilePage({super.key});

  @override
  State<TransporterProfilePage> createState() => _TransporterProfilePageState();
}

class _TransporterProfilePageState extends State<TransporterProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  File? _profileImage;

  // 🔹 Editable text controllers (pretend data loaded from Firebase)
  final TextEditingController nameController =
      TextEditingController(text: "Amit Patel");
  final TextEditingController emailController =
      TextEditingController(text: "amit.patel@example.com");
  final TextEditingController phoneController =
      TextEditingController(text: "9876543210");
  final TextEditingController truckController =
      TextEditingController(text: "MH12AB4567");
  final TextEditingController companyController =
      TextEditingController(text: "Swift Transports Pvt Ltd");
  final TextEditingController passwordController =
      TextEditingController(text: "");

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
      // 🔹 Later connect this to Firebase Firestore update logic.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.cyan[600],
        title: const Text("Transporter Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("No new notifications")),
              );
            },
          ),
        ],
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
                      ? const Icon(Icons.camera_alt,
                          size: 40, color: Colors.cyan)
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              // 🔹 Fields
              _buildTextField(nameController, "Full Name", Icons.person),
              const SizedBox(height: 10),

              _buildTextField(emailController, "Email", Icons.email,
                  inputType: TextInputType.emailAddress),
              const SizedBox(height: 10),

              _buildTextField(phoneController, "Phone Number", Icons.phone,
                  inputType: TextInputType.phone),
              const SizedBox(height: 10),

              _buildTextField(truckController, "Truck Number", Icons.local_shipping),
              const SizedBox(height: 10),

              _buildTextField(companyController, "Transport Company Name",
                  Icons.business),
              const SizedBox(height: 10),

              _buildTextField(passwordController, "Password", Icons.lock,
                  isPassword: true),
              const SizedBox(height: 25),

              // 🔹 Save Changes Button
              ElevatedButton.icon(
                onPressed: _saveProfile,
                icon: const Icon(Icons.save),
                label: const Text("Save Changes"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan[600],
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Reusable text field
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
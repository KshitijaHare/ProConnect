import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WholesalerProfilePage extends StatefulWidget {
  final String wholesalerEmail;

  const WholesalerProfilePage({super.key, required this.wholesalerEmail});

  @override
  State<WholesalerProfilePage> createState() => _WholesalerProfilePageState();
}

class _WholesalerProfilePageState extends State<WholesalerProfilePage>
    with TickerProviderStateMixin {
  // Controllers
  final nameController = TextEditingController();
  final companyController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();
  final businessTypeController = TextEditingController();
  final licenseController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isEditing = false;
  bool isLoading = true;
  File? profileImage;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    fetchWholesalerData();
  }

  @override
  void dispose() {
    nameController.dispose();
    companyController.dispose();
    addressController.dispose();
    phoneController.dispose();
    businessTypeController.dispose();
    licenseController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> fetchWholesalerData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("WholesalerSignin")
          .doc(widget.wholesalerEmail)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          businessTypeController.text = data['Bussiness Type'] ?? '';
          companyController.text = data['Company name'] ?? '';
          confirmPasswordController.text = data['Confirm Password'] ?? '';
          licenseController.text = data['License Number'] ?? '';
          passwordController.text = data['Password'] ?? '';
          addressController.text = data['Wholesaler address number'] ?? '';
          nameController.text = data['Wholesaler name'] ?? '';
          phoneController.text = data['Wholesaler phone number'] ?? '';
          isLoading = false;
        });
        _animationController.forward();
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No data found for this wholesaler")),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error fetching: $e")));
    }
  }

  Future<void> updateProfile() async {
    try {
      await FirebaseFirestore.instance
          .collection("WholesalerSignin")
          .doc(widget.wholesalerEmail)
          .update({
        'Bussiness Type': businessTypeController.text.trim(),
        'Company name': companyController.text.trim(),
        'Confirm Password': confirmPasswordController.text.trim(),
        'License Number': licenseController.text.trim(),
        'Password': passwordController.text.trim(),
        'Wholesaler address number': addressController.text.trim(),
        'Wholesaler name': nameController.text.trim(),
        'Wholesaler phone number': phoneController.text.trim(),
        'Wholesaler email': widget.wholesalerEmail,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
      setState(() => isEditing = false);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error updating: $e")));
    }
  }

  Future<void> pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => profileImage = File(picked.path));
    }
  }

  Widget buildInfoCard(String label, TextEditingController controller, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isEditing
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: controller,
                obscureText: label.toLowerCase().contains("password"),
                decoration: InputDecoration(
                  labelText: label,
                  prefixIcon: Icon(icon, color: const Color(0xFF00838F)),
                  filled: true,
                  fillColor: const Color(0xFFE0F7FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF00838F), width: 2),
                  ),
                ),
              ),
            )
          : ListTile(
              leading: Icon(icon, color: const Color(0xFF00838F)),
              title: Text(label,
                  style: const TextStyle(
                      color: Color(0xFF546E7A),
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              subtitle: Text(
                controller.text,
                style: const TextStyle(
                    color: Color(0xFF263238),
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00838F)))
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF004D40), Color(0xFF00796B)],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    _buildAppBar(),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(25),
                            topRight: Radius.circular(25),
                          ),
                        ),
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              children: [
                                _buildProfileHeader(),
                                const SizedBox(height: 24),
                                buildInfoCard("Wholesaler Name", nameController, Icons.person),
                                buildInfoCard("Company Name", companyController, Icons.business),
                                buildInfoCard("Wholesaler Email",
                                    TextEditingController(text: widget.wholesalerEmail),
                                    Icons.email),
                                buildInfoCard("Phone Number", phoneController, Icons.phone),
                                buildInfoCard("Business Type", businessTypeController, Icons.work),
                                buildInfoCard("License Number", licenseController, Icons.badge),
                                buildInfoCard("Address", addressController, Icons.location_on),
                                buildInfoCard("Password", passwordController, Icons.lock),
                                buildInfoCard("Confirm Password",
                                    confirmPasswordController, Icons.lock_outline),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00838F),
        onPressed: () {
          if (isEditing) {
            updateProfile();
          } else {
            setState(() => isEditing = true);
          }
        },
        child: Icon(isEditing ? Icons.save : Icons.edit, color: Colors.white),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios, color: Colors.white),
            ),
          ),
          const Text(
            "Wholesaler Profile",
            style: TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        GestureDetector(
          onTap: isEditing ? pickProfileImage : null,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[200],
                backgroundImage:
                    profileImage != null ? FileImage(profileImage!) : null,
                child: profileImage == null
                    ? const Icon(Icons.person, size: 50, color: Color(0xFF00838F))
                    : null,
              ),
              if (isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFF00838F),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(nameController.text,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF004D40))),
        Text(businessTypeController.text,
            style: const TextStyle(color: Color(0xFF00796B), fontSize: 14)),
      ],
    );
  }
}
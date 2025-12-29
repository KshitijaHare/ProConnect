import 'dart:io';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RetailerProfilePage extends StatefulWidget {
  final String retailerEmail;

  const RetailerProfilePage({
    super.key,
    required this.retailerEmail,
  });

  @override
  State<RetailerProfilePage> createState() => _RetailerProfilePageState();
}

/// Controller for handling edit/save logic
class RetailerProfileController extends ChangeNotifier {
  bool _isEditing = false;
  bool get isEditing => _isEditing;

  void toggleEdit() {
    _isEditing = !_isEditing;
    notifyListeners();
  }

  void stopEditing() {
    _isEditing = false;
    notifyListeners();
  }
}

class _RetailerProfilePageState extends State<RetailerProfilePage>
    with TickerProviderStateMixin {
  late TextEditingController _nameController;
  late TextEditingController _companyController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _businessTypeController;
  late TextEditingController _licenseController;

  final RetailerProfileController _profileController =
      RetailerProfileController();

  bool _isLoading = true;
  File? _profileImage;
  String documentId = "";
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _companyController = TextEditingController();
    _addressController = TextEditingController();
    _phoneController = TextEditingController();
    _businessTypeController = TextEditingController();
    _licenseController = TextEditingController();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    fetchRetailerData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _businessTypeController.dispose();
    _licenseController.dispose();
    _animationController.dispose();
    _profileController.dispose();
    super.dispose();
  }

  Future<void> fetchRetailerData() async {
    try {
      String loggedInEmail = widget.retailerEmail;
      log("Fetching data for $loggedInEmail");

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection("RetailerSignin")
          .where("Retailer email", isEqualTo: loggedInEmail)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        var doc = querySnapshot.docs.first;
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        setState(() {
          documentId = doc.id;
          _nameController.text = data['Retailer name'] ?? "";
          _companyController.text = data['clgl'] ?? "";
          _addressController.text = data['Retailer address'] ?? "";
          _phoneController.text = data['Retailer phone number'] ?? "";
          _businessTypeController.text = data['Bussiness Type'] ?? "";
          _licenseController.text = data['License Number'] ?? "";
          _isLoading = false;
        });
        _animationController.forward();
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("No profile found for $loggedInEmail"),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      log("Error fetching data: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> updateProfile() async {
    if (documentId.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const Center(child: CircularProgressIndicator(color: Color(0xFF00838F))),
    );

    try {
      await FirebaseFirestore.instance
          .collection("RetailerSignin")
          .doc(documentId)
          .update({
        'Retailer name': _nameController.text.trim(),
        'clgl': _companyController.text.trim(),
        'Retailer address': _addressController.text.trim(),
        'Retailer phone number': _phoneController.text.trim(),
        'Bussiness Type': _businessTypeController.text.trim(),
        'License Number': _licenseController.text.trim(),
      });

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile updated successfully!"),
          backgroundColor: Color(0xFF00C853),
        ),
      );
      _profileController.stopEditing();
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _profileImage = File(picked.path));
    }
  }

  Widget buildInfoCard(
      String label, TextEditingController controller, IconData icon, bool isEditing) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF00838F).withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: isEditing
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Color(0xFF00838F), Color(0xFF00ACC1)]),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Text(label,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF263238))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    maxLines: label == "Address" ? 3 : 1,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFE0F7FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Color(0xFF00838F), width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF00838F), size: 24),
              ),
              title: Text(label,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF546E7A),
                      fontWeight: FontWeight.w500)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(controller.text,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF263238))),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00838F)))
          : AnimatedBuilder(
              animation: _profileController,
              builder: (context, _) {
                final isEditing = _profileController.isEditing;
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF006064),
                        Color(0xFF00838F),
                        Color(0xFF0097A7)
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        _buildAppBar(isEditing),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(30),
                                topRight: Radius.circular(30),
                              ),
                            ),
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    _buildProfileHeader(isEditing),
                                    const SizedBox(height: 24),
                                    buildInfoCard("Full Name", _nameController,
                                        Icons.person_outline, isEditing),
                                    buildInfoCard("Company/CLGL",
                                        _companyController, Icons.business, isEditing),
                                    buildInfoCard("Phone Number",
                                        _phoneController, Icons.phone, isEditing),
                                    const SizedBox(height: 24),
                                    buildInfoCard("Business Type",
                                        _businessTypeController, Icons.category, isEditing),
                                    buildInfoCard("License Number",
                                        _licenseController, Icons.badge, isEditing),
                                    buildInfoCard("Address", _addressController,
                                        Icons.location_on, isEditing),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
      floatingActionButton: AnimatedBuilder(
        animation: _profileController,
        builder: (context, _) {
          if (_profileController.isEditing) {
            return FloatingActionButton.extended(
              onPressed: updateProfile,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text("Save",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: const Color(0xFF00838F),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildAppBar(bool isEditing) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
            ),
          ),
          const Text("Retailer Profile",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          GestureDetector(
            onTap: () {
              if (isEditing) {
                updateProfile();
              } else {
                _profileController.toggleEdit();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(
                isEditing ? Icons.check : Icons.edit,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(bool isEditing) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF006064), Color(0xFF00838F)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF00838F).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: isEditing ? pickProfileImage : null,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  backgroundImage:
                      _profileImage != null ? FileImage(_profileImage!) : null,
                  child: _profileImage == null
                      ? const Icon(Icons.person,
                          size: 50, color: Color(0xFF00838F))
                      : null,
                ),
                if (isEditing)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFF00ACC1), Color(0xFF00E5FF)]),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child:
                          const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(_nameController.text,
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 8),
          Text(_businessTypeController.text,
              style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
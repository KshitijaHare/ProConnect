import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class AgencyProfilePage extends StatefulWidget {
  const AgencyProfilePage({Key? key}) : super(key: key);

  @override
  State<AgencyProfilePage> createState() => _AgencyProfilePageState();
}

class _AgencyProfilePageState extends State<AgencyProfilePage>
    with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isEditing = false;
  bool _isLoading = true;
  Map<String, dynamic> agencyData = {};
  File? _profileImage;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadAgencyProfile();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadAgencyProfile() async {
    try {
      final docSnapshot =
          await _firestore
              .collection('AgencySignin')
              .doc("vgk@gmail.com")
              .get();

      if (docSnapshot.exists) {
        setState(() {
          agencyData = docSnapshot.data()!;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No data found for this user")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading data: $e")));
    }

    setState(() => _isLoading = false);
    _controller.forward(from: 0);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _profileImage = File(pickedFile.path));
    }
  }

  Future<void> _updateProfile() async {
    try {
      await _firestore
          .collection('AgencySignin')
          .doc("vgk@gmail.com")
          .update(agencyData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating profile: $e")));
    }
  }

  void _toggleEditMode() {
    setState(() => _isEditing = !_isEditing);
    if (!_isEditing) _updateProfile();
  }

  // 🌊 Custom Wave Header with Gradient and Black Text
  Widget _buildProfileHeader(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipPath(
          clipper: _WaveClipper(),
          child: Container(
            height: 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00BCD4), Color(0xFFB2EBF2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              const SizedBox(height: 80),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage:
                          _profileImage != null
                              ? FileImage(_profileImage!)
                              : const AssetImage('assets/profile image.avif')
                                  as ImageProvider,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  Positioned(
                    bottom: 6,
                    right: 8,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.cyan.shade700.withOpacity(0.3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.cyan),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                agencyData['name'] ?? '',
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.black, // 🖤 Changed from white
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                agencyData['Email'] ?? '',
                style: const TextStyle(
                  color: Colors.black87, // 🖤 Changed from white70
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.cyan.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.cyan.shade200),
                ),
                child: const Text(
                  "Agency Account",
                  style: TextStyle(
                    color: Color(0xFF006064), // 🖤 Dark cyan text
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 🌈 Glassmorphic Editable Card
  Widget _buildTextField({
    required String label,
    required String fieldKey,
    required IconData icon,
    required int index,
  }) {
    final controller = TextEditingController(
      text: agencyData[fieldKey]?.toString() ?? '',
    );
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _controller,
        curve: Interval(index / 10, 1.0, curve: Curves.easeOut),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(index / 10, 1.0, curve: Curves.easeOut),
          ),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.cyan.shade100, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.shade900.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.cyan.shade100,
              child: Icon(icon, color: Colors.cyan.shade800),
            ),
            title: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            subtitle:
                _isEditing
                    ? TextField(
                      controller: controller,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        hintText: "Enter $label",
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.grey.shade500),
                      ),
                      onChanged: (val) => agencyData[fieldKey] = val,
                    )
                    : Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        agencyData[fieldKey]?.toString() ?? '',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 15,
                        ),
                      ),
                    ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.cyan)),
      );
    }

    final fields = [
      {"label": "Name", "key": "name", "icon": Icons.person_outline},
      {"label": "Email", "key": "Email", "icon": Icons.email_outlined},
      {
        "label": "Address",
        "key": "Address",
        "icon": Icons.maps_home_work_outlined,
      },
      {"label": "Phone Number", "key": "Phone Number", "icon": Icons.call},
      {
        "label": "GST Number",
        "key": "GST Number",
        "icon": Icons.receipt_long_outlined,
      },
      {"label": "License", "key": "License", "icon": Icons.verified_outlined},
      {
        "label": "IFSC Code",
        "key": "IFSC code",
        "icon": Icons.privacy_tip_outlined,
      },
      {
        "label": "Business Type",
        "key": "Bussiness Type",
        "icon": Icons.business_center_outlined,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE0F7FA),
      appBar: AppBar(
        elevation: 3,
        backgroundColor: const Color(0xFF0097A7),
        title: const Text(
          "Agency Profile",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isEditing ? Icons.save_rounded : Icons.edit_rounded,
              color: Colors.white,
            ),
            onPressed: _toggleEditMode,
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 25),
            const Padding(
              padding: EdgeInsets.only(left: 22.0, top: 10, bottom: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Account Details",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),
            ...List.generate(fields.length, (i) {
              final f = fields[i] as Map<String, dynamic>;
              return _buildTextField(
                label: f["label"] as String,
                fieldKey: f["key"] as String,
                icon: f["icon"] as IconData,
                index: i,
              );
            }),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// 🌊 Decorative Wave Shape for Header
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 60);
    final controlPoint = Offset(size.width / 2, size.height);
    final endPoint = Offset(size.width, size.height - 60);
    path.quadraticBezierTo(
      controlPoint.dx,
      controlPoint.dy,
      endPoint.dx,
      endPoint.dy,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

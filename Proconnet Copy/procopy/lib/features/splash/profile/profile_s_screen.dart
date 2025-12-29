import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileSScreen extends StatefulWidget {
  const ProfileSScreen({super.key});

  @override
  State<ProfileSScreen> createState() => ProfileSScreenState();
}

class ProfileSScreenState extends State<ProfileSScreen> {
  List SalesmenData = [];

  String SalesmenName = "";
  String SalesmenEmail = "";
  String SalesmenAddress = "";
  String SalesmenNumber = "";
  String SalesmenGST = "";
  String SalesmenAccountNumber = "";
  String SalesmenIFSCCode = "";
  String SalesmenRole = "";
  File? _profileImage;

  // Unique prefix for this profile type
  final String _profilePrefix = "salesmen";

  @override
  void initState() {
    super.initState();
    _loadSalesmenDetails();
  }

  void fetchData() async {
    QuerySnapshot docSnapshot =
        await FirebaseFirestore.instance.collection("notifications").get();
    log(docSnapshot.toString());

    SalesmenData = docSnapshot.docs;

    log("SalesmenData Data: $SalesmenData");
    setState(() {});
  }

  Future<void> _loadSalesmenDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      SalesmenName =
          prefs.getString('${_profilePrefix}_name') ?? "Unknown Salesman";
      SalesmenEmail =
          prefs.getString('${_profilePrefix}_email') ?? "No Email found";
      SalesmenAddress =
          prefs.getString('${_profilePrefix}_address') ?? "No Address found";
      SalesmenNumber =
          prefs.getString('${_profilePrefix}_number') ?? "No Number found";
      SalesmenGST = prefs.getString('${_profilePrefix}_gst') ?? "No GST Number";
      SalesmenAccountNumber =
          prefs.getString('${_profilePrefix}_account') ??
          "No Account Number found";
      SalesmenIFSCCode =
          prefs.getString('${_profilePrefix}_ifsc') ?? "No IFSC Code found";
      SalesmenRole = prefs.getString('${_profilePrefix}_role') ?? "Salesman";

      final imagePath = prefs.getString(
        '${_profilePrefix}_profileImagePath',
      ); // unique key
      if (imagePath != null && imagePath.isNotEmpty) {
        _profileImage = File(imagePath);
      }
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '${_profilePrefix}_profileImagePath',
        pickedFile.path,
      );
    }
  }

  Future<void> _updateField(String key, String newValue) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, newValue);
  }

  // Popup stays within screen
  void _editField({
    required String title,
    required String key,
    required String currentValue,
    required Function(String) onSave,
  }) {
    final TextEditingController controller = TextEditingController(
      text: currentValue,
    );

    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text("Edit $title"),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "Enter new $title",
                border: const OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () async {
                  final newValue = controller.text.trim();
                  if (newValue.isNotEmpty) {
                    onSave(newValue);
                    await _updateField(key, newValue);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("$title updated successfully!")),
                    );
                  }
                  Navigator.of(dialogContext).pop();
                },
                child: const Text("Save"),
              ),
            ],
          ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text("Logout"),
            content: const Text("Are you sure you want to log out?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => ProLoginPage()),
                  );
                },
                child: const Text(
                  "Logout",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.cyan.shade300,
        borderRadius: const BorderRadius.all(Radius.circular(30)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage:
                    _profileImage != null
                        ? FileImage(_profileImage!)
                        : const AssetImage("assets/profile_placeholder.png")
                            as ImageProvider,
                backgroundColor: Colors.white,
              ),
              Positioned(
                bottom: 0,
                right: 4,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.cyan),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            SalesmenName,
            style: const TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            SalesmenEmail,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            SalesmenRole,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableInfoCard({
    required String title,
    required String value,
    required IconData icon,
    required String key,
    required Function(String) onSave,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.cyan.shade100,
          child: Icon(icon, color: Colors.cyan),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(value, style: const TextStyle(color: Colors.grey)),
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: Colors.cyan),
          onPressed: () {
            _editField(
              title: title,
              key: key,
              currentValue: value,
              onSave: onSave,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      margin: const EdgeInsets.all(16),
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _showLogoutConfirmation,
        icon: const Icon(Icons.logout),
        label: const Text("Logout"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        title: const Text("Profile"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildProfileHeader(),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.only(left: 16.0, top: 8),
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
            _buildEditableInfoCard(
              title: "Salesman Name",
              value: SalesmenName,
              icon: Icons.person_outline,
              key: '${_profilePrefix}_name',
              onSave: (val) => setState(() => SalesmenName = val),
            ),
            _buildEditableInfoCard(
              title: "Salesman Email",
              value: SalesmenEmail,
              icon: Icons.email_outlined,
              key: '${_profilePrefix}_email',
              onSave: (val) => setState(() => SalesmenEmail = val),
            ),
            _buildEditableInfoCard(
              title: "Salesman Address",
              value: SalesmenAddress,
              icon: Icons.maps_home_work_outlined,
              key: '${_profilePrefix}_address',
              onSave: (val) => setState(() => SalesmenAddress = val),
            ),
            _buildEditableInfoCard(
              title: "Salesman Number",
              value: SalesmenNumber,
              icon: Icons.call,
              key: '${_profilePrefix}_number',
              onSave: (val) => setState(() => SalesmenNumber = val),
            ),
            _buildEditableInfoCard(
              title: "GST (Optional)",
              value: SalesmenGST,
              icon: Icons.receipt_long_outlined,
              key: '${_profilePrefix}_gst',
              onSave: (val) => setState(() => SalesmenGST = val),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 16.0, top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Bank Details",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),
            _buildEditableInfoCard(
              title: "Account Number",
              value: SalesmenAccountNumber,
              icon: Icons.account_balance,
              key: '${_profilePrefix}_account',
              onSave: (val) => setState(() => SalesmenAccountNumber = val),
            ),
            _buildEditableInfoCard(
              title: "IFSC Code",
              value: SalesmenIFSCCode,
              icon: Icons.privacy_tip_outlined,
              key: '${_profilePrefix}_ifsc',
              onSave: (val) => setState(() => SalesmenIFSCCode = val),
            ),
            _buildLogoutButton(),
          ],
        ),
      ),
    );
  }
}

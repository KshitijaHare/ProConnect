import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:procopy/pdf_readaer.dart'; // your PDF viewer page

class ProfileCPage extends StatefulWidget {
  const ProfileCPage({super.key});

  @override
  State<ProfileCPage> createState() => _ProfileCPageState();
}

class _ProfileCPageState extends State<ProfileCPage> {
  File? _image;
  bool _isLoading = true;
  Map<String, dynamic>? _companyData;

  final _picker = ImagePicker();

  // for PDF uploads
  List<File> uploadedPDFs = [];

  @override
  void initState() {
    super.initState();
    _fetchCompanyData();
  }

  // 🔹 Fetch company data for the currently logged-in user's email
  Future<void> _fetchCompanyData() async {
    try {
      final email = FirebaseAuth.instance.currentUser?.email;

      if (email == null) {
        debugPrint("⚠️ No logged-in user found.");
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // ✅ Fetch document using logged-in user's email
      final doc =
          await FirebaseFirestore.instance
              .collection('CompanySignin')
              .doc(email)
              .get();

      if (doc.exists) {
        _companyData = doc.data();
        log("✅ Company data loaded for $email: ${_companyData.toString()}");
      } else {
        log("❌ No document found for email: $email");
      }
    } catch (e) {
      debugPrint("Error fetching company data: $e");
    }

    setState(() {
      _isLoading = false;
    });
  }

  // 🔹 Update a single field in Firestore
  Future<void> _updateField(String key, String newValue) async {
    final email = FirebaseAuth.instance.currentUser?.email;

    if (email == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No logged-in user found.")));
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('CompanySignin')
          .doc(email)
          .update({key: newValue});

      setState(() {
        _companyData?[key] = newValue;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("$key updated successfully!")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating $key: $e")));
    }
  }

  // 🔹 Show dialog to edit a field
  void _showEditDialog(String title, String key, String currentValue) {
    final controller = TextEditingController(text: currentValue);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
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
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  final newValue = controller.text.trim();
                  if (newValue.isNotEmpty) {
                    await _updateField(key, newValue);
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
                  foregroundColor: Colors.white,
                ),
                child: const Text("Save"),
              ),
            ],
          ),
    );
  }

  // 🔹 Pick a new profile image (local only)
  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _image = File(picked.path));
      // (Optional) Upload to Firebase Storage here if needed
    }
  }

  // 🔹 Pick PDF documents
  Future<void> pickPDF() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        uploadedPDFs.add(File(result.files.single.path!));
        log("✅ PDF Uploaded: ${result.files.single.path}");
      });
    }
  }

  // 🔹 Logout the current user
  void _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ProLoginPage()),
    );
  }

  // 🔹 Build each editable info tile
  Widget _buildInfoTile(
    String title,
    String key,
    String? value,
    IconData icon,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.cyan.shade100,
          child: Icon(icon, color: Colors.cyan.shade700),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          value ?? "—",
          style: const TextStyle(color: Colors.black54),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: Colors.cyan),
          onPressed: () => _showEditDialog(title, key, value ?? ""),
        ),
      ),
    );
  }

  // 🔹 Build uploaded PDF list
  Widget buildUploadedPDFList(List<File> uploadedPDFs, BuildContext context) {
    if (uploadedPDFs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        child: Text('No PDFs uploaded yet.'),
      );
    } else {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: uploadedPDFs.length,
        itemBuilder: (context, index) {
          final pdfFile = uploadedPDFs[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            child: ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: Text(
                pdfFile.path.split('/').last,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PDFUploader()),
                );
              },
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.cyan)),
      );
    }

    if (_companyData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Profile")),
        body: const Center(child: Text("No profile data found.")),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Company Profile"),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage:
                      _image != null
                          ? FileImage(_image!)
                          : const AssetImage('assets/profile_placeholder.png')
                              as ImageProvider,
                ),
                Positioned(
                  bottom: 0,
                  right: 4,
                  child: InkWell(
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
            const SizedBox(height: 12),
            Text(
              _companyData?['name'] ?? "",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              _companyData?['email'] ?? "",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // 🔹 Editable fields
            _buildInfoTile(
              "Company Name",
              "name",
              _companyData?['name'],
              Icons.business,
            ),
            _buildInfoTile(
              "Account Holder Name",
              "Account Holder Name",
              _companyData?['Account Holder Name'],
              Icons.person,
            ),
            _buildInfoTile(
              "Account Number",
              "Account Number",
              _companyData?['Account Number'],
              Icons.account_balance,
            ),
            _buildInfoTile(
              "Address",
              "Address",
              _companyData?['Address'],
              Icons.location_on,
            ),
            _buildInfoTile(
              "Email",
              "Email",
              _companyData?['Email'],
              Icons.email,
            ),
            _buildInfoTile(
              "IFSC Code",
              "IFSC code",
              _companyData?['IFSC code'],
              Icons.code,
            ),
            _buildInfoTile(
              "Phone Number",
              "Phone Number",
              _companyData?['Phone Number'],
              Icons.phone,
            ),
            _buildInfoTile(
              "GST Number",
              "GST Number",
              _companyData?['GST Number'],
              Icons.receipt_long,
            ),

            const SizedBox(height: 25),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Uploaded Documents",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Upload button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text("Upload PDF"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
                  foregroundColor: Colors.white,
                ),
                onPressed: pickPDF,
              ),
            ),

            // Show uploaded PDFs
            buildUploadedPDFList(uploadedPDFs, context),
          ],
        ),
      ),
    );
  }
}

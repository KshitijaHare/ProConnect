// salesman_profile_page.dart
import 'dart:io';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Replace these imports with your actual login/home pages if needed
// import 'log_in.dart'; // SupplyChainLoginPage or ProLoginPage should be defined here
// import 'package:procopy/(a)homepage.dart'; // optional

class SalesmanSignUpPage extends StatefulWidget {
  const SalesmanSignUpPage({super.key});

  @override
  State<SalesmanSignUpPage> createState() => _SalesmanSignUpPageState();
}

class _SalesmanSignUpPageState extends State<SalesmanSignUpPage> {
  // Mode: true = profile view, false = registration view
  bool _isProfileMode = false;

  // Track if lat/lng were auto-filled from preset
  bool _autoFilledFromPreset = false;

  // Form controllers (registration)
  final TextEditingController _salesmanNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _businessTypeController = TextEditingController();
  final TextEditingController _accountHolderController =
      TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Map / Area controllers (new)
  final TextEditingController _areaNameController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();
  final TextEditingController _radiusController = TextEditingController();

  String? selectedPresetKey;
  final Map<String, Map<String, dynamic>> sampleAreas = {
    'Enter custom area': {},
    'Pune Factory': {'lat': 18.5204, 'lng': 73.8567, 'radius': 500},
    'Mumbai Office': {'lat': 19.0760, 'lng': 72.8777, 'radius': 700},
  };

  // Profile fields (mirrors the controllers but used to show saved values)
  String _name = "Unknown User";
  String _email = "No Email";
  String _company = "No Company";
  String _address = "No Address";
  String _phone = "No Number";
  String _businessType = "Not specified";
  String _accountHolder = "No Account Holder";
  String _accountNumber = "No Account Number";
  String _ifsc = "No IFSC";
  String _role = "Salesman";

  // Also keep local strings for area fields in profile view
  String _selectedArea = "";
  String _areaName = "";
  String _latitude = "";
  String _longitude = "";
  String _radius = "";

  File? _profileImage;
  File? _idProof;
  File? _bankProof;

  // UI colors
  final Color _primaryCyan = const Color(0xFF00BCD4);
  final Color _lightCyan = const Color(0xFFB2EBF2);
  final Color _darkCyan = const Color(0xFF0097A7);

  // Firestore reference
  final CollectionReference _salesmenCol = FirebaseFirestore.instance
      .collection('SalesmenSignin');

  @override
  void initState() {
    super.initState();
    _loadSavedProfile();
  }

  Future<void> _loadSavedProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final bool registered = prefs.getBool('isRegistered') ?? false;

    setState(() {
      _isProfileMode = registered;
      _name = prefs.getString('name') ?? _name;
      _email = prefs.getString('email') ?? _email;
      _company = prefs.getString('company') ?? _company;
      _address = prefs.getString('address') ?? _address;
      _phone = prefs.getString('phone') ?? _phone;
      _businessType = prefs.getString('businessType') ?? _businessType;
      _accountHolder = prefs.getString('accountHolder') ?? _accountHolder;
      _accountNumber = prefs.getString('accountNumber') ?? _accountNumber;
      _ifsc = prefs.getString('ifsc') ?? _ifsc;
      _role = prefs.getString('role') ?? _role;

      // area/map fields
      _selectedArea = prefs.getString('selectedArea') ?? "";
      selectedPresetKey =
          (_selectedArea.isEmpty) ? 'Enter custom area' : _selectedArea;
      _areaName = prefs.getString('areaName') ?? "";
      _latitude = prefs.getString('latitude') ?? "";
      _longitude = prefs.getString('longitude') ?? "";
      _radius = prefs.getString('radius') ?? "";

      // populate controllers with saved data
      _salesmanNameController.text = _name == "Unknown User" ? "" : _name;
      _emailController.text = _email == "No Email" ? "" : _email;
      _companyNameController.text = _company == "No Company" ? "" : _company;
      _addressController.text = _address == "No Address" ? "" : _address;
      _phoneController.text = _phone == "No Number" ? "" : _phone;
      _businessTypeController.text =
          _businessType == "Not specified" ? "" : _businessType;
      _accountHolderController.text =
          _accountHolder == "No Account Holder" ? "" : _accountHolder;
      _accountNumberController.text =
          _accountNumber == "No Account Number" ? "" : _accountNumber;
      _ifscController.text = _ifsc == "No IFSC" ? "" : _ifsc;

      _areaNameController.text = _areaName;
      _latController.text = _latitude;
      _lngController.text = _longitude;
      _radiusController.text = _radius;

      final imagePath = prefs.getString('profileImagePath');
      if (imagePath != null && imagePath.isNotEmpty) {
        _profileImage = File(imagePath);
      }

      final idPath = prefs.getString('idProofPath');
      if (idPath != null && idPath.isNotEmpty) {
        _idProof = File(idPath);
      }
      final bankPath = prefs.getString('bankProofPath');
      if (bankPath != null && bankPath.isNotEmpty) {
        _bankProof = File(bankPath);
      }
    });
  }

  // Pick profile image
  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final file = File(picked.path);
      setState(() => _profileImage = file);

      // Save locally & update Firestore if we already have email
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profileImagePath', picked.path);

      if (_email.isNotEmpty && _email != "No Email") {
        await _salesmenCol.doc(_email).set({
          'profileImagePath': picked.path,
        }, SetOptions(merge: true));
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Profile image updated.")));
      }
    }
  }

  // Pick documents (ID or bank)
  Future<void> _pickDocument(String type) async {
    final result = await FilePicker.platform.pickFiles(
      allowedExtensions: ['pdf', 'jpg', 'png'],
      type: FileType.custom,
    );
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      setState(() {
        if (type == 'id') _idProof = file;
        if (type == 'bank') _bankProof = file;
      });

      final prefs = await SharedPreferences.getInstance();
      if (type == 'id') {
        await prefs.setString('idProofPath', file.path);
      } else {
        await prefs.setString('bankProofPath', file.path);
      }

      // update Firestore path as well (merge)
      if (_email.isNotEmpty && _email != "No Email") {
        await _salesmenCol.doc(_email).set({
          type == 'id' ? 'idProofPath' : 'bankProofPath': file.path,
        }, SetOptions(merge: true));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              type == 'id' ? "ID uploaded." : "Bank proof uploaded.",
            ),
          ),
        );
      }
    }
  }

  void showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  // Registration -> store in Firestore and SharedPreferences and switch to profile mode
  Future<void> _registerSalesman() async {
    String username = _salesmanNameController.text.trim();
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
        // Send email to registered user
      } on FirebaseAuthException catch (e) {
        showSnackBar("Signup failed: ${e.message}");
      }
    } else {
      showSnackBar("Please enter Username and Password");
    }

    if (_salesmanNameController.text.isEmpty ||
        _companyNameController.text.isEmpty ||
        _addressController.text.isEmpty ||
        _areaNameController.text.isEmpty ||
        _latController.text.isEmpty ||
        _lngController.text.isEmpty ||
        _radiusController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _businessTypeController.text.isEmpty ||
        _accountHolderController.text.isEmpty ||
        _accountNumberController.text.isEmpty ||
        _ifscController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _idProof == null ||
        _bankProof == null ||
        _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all required fields & upload documents"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Passwords do not match"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final email = _emailController.text.trim();

    final Map<String, dynamic> data = {
      "Salesman Name": _salesmanNameController.text.trim(),
      "Salesman Email": email,
      "Company name": _companyNameController.text.trim(),
      "address": _addressController.text.trim(),
      "phone number": _phoneController.text.trim(),
      "Business Type": _businessTypeController.text.trim(),
      "Account Holder name": _accountHolderController.text.trim(),
      "Account number": _accountNumberController.text.trim(),
      "IFSC": _ifscController.text.trim(),
      // Note: Do NOT save plaintext passwords in production. This is demo-only.
      "password": _passwordController.text.trim(),
      // Local file paths (if present)
      "profileImagePath": _profileImage?.path ?? "",
      "idProofPath": _idProof?.path ?? "",
      "bankProofPath": _bankProof?.path ?? "",
      // location fields (new)
      "selectedArea": selectedPresetKey ?? '',
      "areaName": _areaNameController.text.trim(),
      "latitude": _latController.text.trim(),
      "longitude": _lngController.text.trim(),
      "radius": _radiusController.text.trim(),
      "role": "Salesman",
      "registeredAt": DateTime.now().toIso8601String(),
    };

    try {
      await _salesmenCol.doc(email).set(data);
      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isRegistered', true);
      await prefs.setString('name', data["Salesman Name"]);
      await prefs.setString('email', email);
      await prefs.setString('company', data["Company name"]);
      await prefs.setString('address', data["address"]);
      await prefs.setString('phone', data["phone number"]);
      await prefs.setString('businessType', data["Business Type"]);
      await prefs.setString('accountHolder', data["Account Holder name"]);
      await prefs.setString('accountNumber', data["Account number"]);
      await prefs.setString('ifsc', data["IFSC"]);
      await prefs.setString('role', "Salesman");

      // save location prefs
      await prefs.setString('selectedArea', selectedPresetKey ?? '');
      await prefs.setString('areaName', _areaNameController.text.trim());
      await prefs.setString('latitude', _latController.text.trim());
      await prefs.setString('longitude', _lngController.text.trim());
      await prefs.setString('radius', _radiusController.text.trim());

      if (_profileImage != null) {
        await prefs.setString('profileImagePath', _profileImage!.path);
      }
      if (_idProof != null) {
        await prefs.setString('idProofPath', _idProof!.path);
      }
      if (_bankProof != null) {
        await prefs.setString('bankProofPath', _bankProof!.path);
      }

      // Update local state to profile mode
      setState(() {
        _isProfileMode = true;
        _name = data["Salesman Name"];
        _email = email;
        _company = data["Company name"];
        _address = data["address"];
        _phone = data["phone number"];
        _businessType = data["Business Type"];
        _accountHolder = data["Account Holder name"];
        _accountNumber = data["Account number"];
        _ifsc = data["IFSC"];
        _selectedArea = selectedPresetKey ?? '';
        _areaName = _areaNameController.text.trim();
        _latitude = _latController.text.trim();
        _longitude = _lngController.text.trim();
        _radius = _radiusController.text.trim();
      });

      // Clear sensitive controllers (optionally)

      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) {
              return ProLoginPage();
            },
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registered & saved to Firestore.")),
        );
      }
      // Optionally navigate to Homepage if you want:
      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Homepage(username: '', email: '',)));
    } catch (e, st) {
      log("Firestore write error: $e\n$st");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to register. Try again."),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
    log("************************************clear***************");
    _salesmanNameController.clear();
    _companyNameController.clear();
    _addressController.clear();
    _areaNameController.clear();
    _latController.clear();
    _lngController.clear();
    _radiusController.clear();
    _phoneController.clear();
    _businessTypeController.clear();
    _accountHolderController.clear();
    _accountNumberController.clear();
    _ifscController.clear();
    _salesmanNameController.clear();
    _areaNameController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
  }

  // Update a single profile field locally and in Firestore
  Future<void> _updateProfileField(String fieldKey, String newValue) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(fieldKey, newValue);

    // Map our prefs keys to Firestore keys:
    final Map<String, String> firestoreKeyMap = {
      'name': 'Salesman Name',
      'email': 'Salesman Email',
      'company': 'Company name',
      'address': 'address',
      'phone': 'phone number',
      'businessType': 'Business Type',
      'accountHolder': 'Account Holder name',
      'accountNumber': 'Account number',
      'ifsc': 'IFSC',
      // new keys
      'selectedArea': 'selectedArea',
      'areaName': 'areaName',
      'latitude': 'latitude',
      'longitude': 'longitude',
      'radius': 'radius',
    };

    try {
      final docId = prefs.getString('email') ?? _email;
      if (docId.isNotEmpty) {
        final fsKey = firestoreKeyMap[fieldKey] ?? fieldKey;
        await _salesmenCol.doc(docId).set({
          fsKey: newValue,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      log("Failed updating firestore for $fieldKey: $e");
    }
  }

  // Show a dialog to edit a field
  void _showEditDialog({
    required String title,
    required String prefKey,
    required String currentValue,
    required Function(String) onSaveLocal,
  }) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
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
              TextButton(
                onPressed: () async {
                  final newValue = controller.text.trim();
                  if (newValue.isNotEmpty) {
                    onSaveLocal(newValue);
                    await _updateProfileField(prefKey, newValue);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("$title updated.")),
                      );
                    }
                  }
                  Navigator.pop(context);
                },
                child: const Text("Save"),
              ),
            ],
          ),
    );
  }

  // Logout: clear locally stored prefs and navigate to login
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ProLoginPage(),
        ), // or SupplyChainLoginPage()
      );
    }
  }

  // Build registration form (when _isProfileMode == false)
  Widget _buildRegistrationForm() {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [_primaryCyan, _lightCyan]),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Text(
                  "Salesman Registration",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                GestureDetector(
                  onTap: _pickProfileImage,
                  child: CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white,
                    backgroundImage:
                        _profileImage != null
                            ? FileImage(_profileImage!)
                            : null,
                    child:
                        _profileImage == null
                            ? Icon(
                              Icons.add_a_photo,
                              color: _darkCyan,
                              size: 34,
                            )
                            : null,
                  ),
                ),
                const SizedBox(height: 18),

                _buildTextField(
                  controller: _salesmanNameController,
                  label: "Name",
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _emailController,
                  label: "Email",
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _companyNameController,
                  label: "Company",
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _addressController,
                  label: "Address",
                ),
                const SizedBox(height: 12),

                // === INSERTED AREA / MAP UI BLOCK (below Address) ===
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Choose an area:'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedPresetKey ?? 'Enter custom area',
                  items:
                      sampleAreas.keys
                          .map(
                            (k) => DropdownMenuItem(value: k, child: Text(k)),
                          )
                          .toList(),
                  onChanged: (v) {
                    setState(() {
                      selectedPresetKey = v;
                      if (v != null &&
                          v != 'Enter custom area' &&
                          sampleAreas.containsKey(v)) {
                        final d = sampleAreas[v]!;
                        // auto-fill
                        _latController.text = (d['lat'] ?? '').toString();
                        _lngController.text = (d['lng'] ?? '').toString();
                        _radiusController.text = (d['radius'] ?? '').toString();
                        _areaNameController.text = v;
                        _autoFilledFromPreset = true;
                      } else {
                        // custom area selected - clear auto-filled flags (keep existing text if any)
                        _autoFilledFromPreset = false;
                        // don't overwrite user's custom entries
                      }
                    });
                  },
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
                if (selectedPresetKey == 'Enter custom area' ||
                    selectedPresetKey == null) ...[
                  const SizedBox(height: 12),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Custom area name:'),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _areaNameController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  // keep spacing consistent even when preset selected
                  const SizedBox(height: 12),
                ],

                // Latitude & Longitude in one row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _latController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Latitude',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _lngController,

                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Longitude',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_autoFilledFromPreset) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Auto-filled from preset',
                      style: TextStyle(fontSize: 12, color: Colors.black),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _radiusController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Radius in meters',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // === END AREA / MAP UI BLOCK ===
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _phoneController,
                  label: "Phone",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _businessTypeController,
                  label: "Business Type",
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _accountHolderController,
                  label: "Account Holder",
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _accountNumberController,
                  label: "Account Number",
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _buildTextField(controller: _ifscController, label: "IFSC"),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildDocPicker("Upload ID Proof", _idProof, 'id'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildDocPicker(
                        "Upload Bank Proof",
                        _bankProof,
                        'bank',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                _buildTextField(
                  controller: _passwordController,
                  label: "Password",
                  isPassword: true,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _confirmPasswordController,
                  label: "Confirm Password",
                  isPassword: true,
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _registerSalesman,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryCyan,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 40,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "Register",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Build a standard text field used in registration
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _darkCyan),
        filled: true,
        fillColor: Colors.white.withOpacity(0.95),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _primaryCyan, width: 2),
        ),
      ),
    );
  }

  Widget _buildDocPicker(String label, File? file, String type) {
    return GestureDetector(
      onTap: () => _pickDocument(type),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _primaryCyan, width: 1.2),
        ),
        child: Center(
          child:
              file == null
                  ? Text(label, style: TextStyle(color: _darkCyan))
                  : Text(
                    "📄 ${file.path.split('/').last}",
                    style: TextStyle(
                      color: _darkCyan,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
        ),
      ),
    );
  }

  // Build profile UI
  // Widget _buildProfileView() {
  //   return Scaffold(
  //     backgroundColor: Colors.cyan.shade50,
  //     appBar: AppBar(
  //       backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
  //       title: const Text("Profile"),
  //       centerTitle: true,
  //       actions: [
  //         IconButton(
  //           onPressed: _logout,
  //           icon: const Icon(Icons.logout),
  //           tooltip: "Logout",
  //         )
  //       ],
  //     ),
  //     body: SingleChildScrollView(
  //       child: Column(
  //         children: [
  //           const SizedBox(height: 12),
  //           _buildProfileHeader(),
  //           const SizedBox(height: 12),
  //           const Padding(
  //             padding: EdgeInsets.only(left: 16.0, top: 8),
  //             child: Align(
  //               alignment: Alignment.centerLeft,
  //               child: Text(
  //                 "Account Details",
  //                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black54),
  //               ),
  //             ),
  //           ),
  //           _buildEditableInfoCard(title: "Name", value: _name, icon: Icons.person_outline, prefKey: 'name', onSaveLocal: (val) => setState(() => _name = val)),
  //           _buildEditableInfoCard(title: "Email", value: _email, icon: Icons.email_outlined, prefKey: 'email', onSaveLocal: (val) => setState(() => _email = val)),
  //           _buildEditableInfoCard(title: "Company", value: _company, icon: Icons.business_outlined, prefKey: 'company', onSaveLocal: (val) => setState(() => _company = val)),
  //           _buildEditableInfoCard(title: "Address", value: _address, icon: Icons.maps_home_work_outlined, prefKey: 'address', onSaveLocal: (val) => setState(() => _address = val)),
  //           _buildEditableInfoCard(title: "Number", value: _phone, icon: Icons.call, prefKey: 'phone', onSaveLocal: (val) => setState(() => _phone = val)),
  //           _buildEditableInfoCard(title: "Business Type", value: _businessType, icon: Icons.storefront_outlined, prefKey: 'businessType', onSaveLocal: (val) => setState(() => _businessType = val)),
  //           const Padding(
  //             padding: EdgeInsets.only(left: 16.0, top: 8),
  //             child: Align(
  //               alignment: Alignment.centerLeft,
  //               child: Text(
  //                 "Bank Details",
  //                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black54),
  //               ),
  //             ),
  //           ),
  //           _buildEditableInfoCard(title: "Account Holder", value: _accountHolder, icon: Icons.account_box_outlined, prefKey: 'accountHolder', onSaveLocal: (val) => setState(() => _accountHolder = val)),
  //           _buildEditableInfoCard(title: "Account Number", value: _accountNumber, icon: Icons.account_balance, prefKey: 'accountNumber', onSaveLocal: (val) => setState(() => _accountNumber = val)),
  //           _buildEditableInfoCard(title: "IFSC Code", value: _ifsc, icon: Icons.privacy_tip_outlined, prefKey: 'ifsc', onSaveLocal: (val) => setState(() => _ifsc = val)),

  //           const Padding(
  //             padding: EdgeInsets.only(left: 16.0, top: 8),
  //             child: Align(
  //               alignment: Alignment.centerLeft,
  //               child: Text(
  //                 "Location Details",
  //                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black54),
  //               ),
  //             ),
  //           ),

  //           // Location editable cards
  //           _buildEditableInfoCard(
  //             title: "Selected Area",
  //             value: (_selectedArea.isEmpty) ? "Not set" : _selectedArea,
  //             icon: Icons.map_outlined,
  //             prefKey: 'selectedArea',
  //             onSaveLocal: (val) {
  //               setState(() {
  //                 _selectedArea = val;
  //                 selectedPresetKey = val;
  //               });
  //             },
  //           ),
  //           _buildEditableInfoCard(
  //             title: "Area Name",
  //             value: (_areaName.isEmpty) ? "Not set" : _areaName,
  //             icon: Icons.location_city,
  //             prefKey: 'areaName',
  //             onSaveLocal: (val) {
  //               setState(() {
  //                 _areaName = val;
  //                 _areaNameController.text = val;
  //               });
  //             },
  //           ),
  //           _buildEditableInfoCard(
  //             title: "Latitude",
  //             value: (_latitude.isEmpty) ? "Not set" : _latitude,
  //             icon: Icons.my_location,
  //             prefKey: 'latitude',
  //             onSaveLocal: (val) {
  //               setState(() {
  //                 _latitude = val;
  //                 _latController.text = val;
  //               });
  //             },
  //           ),
  //           _buildEditableInfoCard(
  //             title: "Longitude",
  //             value: (_longitude.isEmpty) ? "Not set" : _longitude,
  //             icon: Icons.location_searching,
  //             prefKey: 'longitude',
  //             onSaveLocal: (val) {
  //               setState(() {
  //                 _longitude = val;
  //                 _lngController.text = val;
  //               });
  //             },
  //           ),
  //           _buildEditableInfoCard(
  //             title: "Radius (m)",
  //             value: (_radius.isEmpty) ? "Not set" : _radius,
  //             icon: Icons.radar,
  //             prefKey: 'radius',
  //             onSaveLocal: (val) {
  //               setState(() {
  //                 _radius = val;
  //                 _radiusController.text = val;
  //               });
  //             },
  //           ),

  //           const SizedBox(height: 20),
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 16),
  //             child: ElevatedButton.icon(
  //               onPressed: () {
  //                 // For demonstration, lets allow editing password or other actions - not implemented
  //                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Use edit icons to update fields.")));
  //               },
  //               icon: const Icon(Icons.edit),
  //               label: const Text("Edit Profile"),
  //               style: ElevatedButton.styleFrom(backgroundColor: _primaryCyan, padding: const EdgeInsets.symmetric(vertical: 14)),
  //             ),
  //           ),
  //           const SizedBox(height: 30),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildProfileHeader() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 52,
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
                  onTap: _pickProfileImage,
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
            _name,
            style: const TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            _email,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            _role,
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
    required String prefKey,
    required Function(String) onSaveLocal,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
          onPressed:
              () => _showEditDialog(
                title: title,
                prefKey: prefKey,
                currentValue: value,
                onSaveLocal: onSaveLocal,
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildRegistrationForm();
  }
}

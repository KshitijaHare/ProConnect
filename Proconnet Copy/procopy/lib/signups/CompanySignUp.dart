// import 'dart:io';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:procopy/features/agency%20dashboard/(a)homepage.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
//import 'package:procopy/view/homepage.dart'; // or your company homepage

class CompanySignUpPage extends StatefulWidget {
  const CompanySignUpPage({super.key});

  @override
  State<CompanySignUpPage> createState() => _CompanySignUpPageState();
}

class _CompanySignUpPageState extends State<CompanySignUpPage> {
  // List CompanySignin = [];

  // void initState() {
  //   super.initState();
  //   fetchData();
  // }

  // void fetchData() async {
  //   QuerySnapshot docSnapshot =
  //       await FirebaseFirestore.instance.collection("CompanySignin").get();
  //   log(docSnapshot.toString());

  //   CompanySignin = docSnapshot.docs;

  //   log("CompanySignin : $CompanySignin");
  //   setState(() {});
  // }

  // final _formKey = GlobalKey<FormState>();

  // List _companyType = [];

  // Controllers

  List<File> uploadedPDFs = [];

  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _accountHolderController =
      TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();


      final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  File? _profilePhoto;
  File? _companyLicence;
  File? _identityProof;
  File? _bankProof;

  String? _selectedBusinessType;
  final List<String> _businessTypes = [
    'Electronics',
    'Agriculture',
    'Incense Stick',
  ];

  final Color _primaryCyan = const Color(0xFF00BCD4);
  final Color _lightCyan = const Color(0xFFB2EBF2);
  final Color _darkCyan = const Color(0xFF0097A7);

  // Pick Profile Photo
  Future<void> _pickProfilePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _profilePhoto = File(pickedFile.path);
      });
    }
  }

  Future<void> pickPDF() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        uploadedPDFs.add(File(result.files.single.path!));
      });
    }
  }

  void showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Pick documents
 Future<void> pickDocument(String type) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['pdf', 'jpg', 'png'],
  );

  if (result != null && result.files.single.path != null) {
    final pickedFile = File(result.files.single.path!);

    setState(() {
      switch (type) {
        case 'licence':
          _companyLicence = pickedFile;
          break;
        case 'identity':
          _identityProof = pickedFile;
          break;
        case 'bank':
          _bankProof = pickedFile;
          break;
        case 'uploadedPDF':
          uploadedPDFs.add(pickedFile);
          break;
        default:
          log("⚠️ Unknown document type: $type");
      }
    });

    log("✅ Document of type '$type' selected: ${pickedFile.path}");
  } else {
    log("❌ No document selected for type: $type");
  }
}


  // Submit form
  void _submitForm() {
    if (_companyNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _addressController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _selectedBusinessType == null ||
        _accountHolderController.text.isEmpty ||
        _accountNumberController.text.isEmpty ||
        _ifscController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _companyLicence == null ||
        _identityProof == null ||
        _bankProof == null) {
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Company registered successfully!"),
        backgroundColor: _primaryCyan,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => Homepage(username: '', email: ''),
      ),
    );
  }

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
        fillColor: Colors.white.withOpacity(0.9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: _primaryCyan, width: 2),
        ),
      ),
    );
  }

  Widget _buildDocumentPicker(String label, File? file, String type) {
    return GestureDetector(
      onTap: () => pickDocument(type),
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _primaryCyan, width: 1.5),
        ),
        child: Center(
          child:
              file == null
                  ? Text(label, style: TextStyle(color: _darkCyan))
                  : Text(
                    "📄 ${file.path.split('/').last}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _darkCyan,
                    ),
                  ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_primaryCyan, _lightCyan],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Text(
                  "Company Registration",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                // Profile photo
                GestureDetector(
                  onTap: _pickProfilePhoto,
                  child: CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white,
                    backgroundImage:
                        _profilePhoto != null
                            ? FileImage(_profilePhoto!)
                            : null,
                    child:
                        _profilePhoto == null
                            ? Icon(
                              Icons.add_a_photo,
                              color: _darkCyan,
                              size: 35,
                            )
                            : null,
                  ),
                ),
                const SizedBox(height: 25),

                _buildTextField(
                  controller: _companyNameController,
                  label: "Company Name",
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _emailController,
                  label: "Company Email",
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _addressController,
                  label: "Company Address",
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _phoneController,
                  label: "Company Phone Number",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 15),

                // Business Type
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _primaryCyan),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      hint: const Text("Select Business Type"),
                      value: _selectedBusinessType,
                      isExpanded: true,
                      items:
                          _businessTypes
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                      onChanged:
                          (val) => setState(() => _selectedBusinessType = val),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                _buildTextField(
                  controller: _gstController,
                  label: "GST Number (Optional)",
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _accountHolderController,
                  label: "Account Holder Name",
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _accountNumberController,
                  label: "Account Number",
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _ifscController,
                  label: "IFSC Code",
                ),
                const SizedBox(height: 15),

                _buildDocumentPicker(
                  "Upload Company Licence",
                  _companyLicence,
                  'licence',
                ),
                const SizedBox(height: 15),
                _buildDocumentPicker(
                  "Upload Identity Proof",
                  _identityProof,
                  'identity',
                ),
                const SizedBox(height: 15),
                _buildDocumentPicker("Upload Bank Proof", _bankProof, 'bank'),
                const SizedBox(height: 25),

                _buildTextField(
                  controller: _passwordController,
                  label: "Password",
                  isPassword: true,
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _confirmPasswordController,
                  label: "Confirm Password",
                  isPassword: true,
                ),
                const SizedBox(height: 25),

                ElevatedButton(
                  onPressed: () async {

     String username = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (username.isNotEmpty && password.isNotEmpty) {
      try {
        UserCredential userCredential = await _firebaseAuth
            .createUserWithEmailAndPassword(email: username, password: password);

        log(username);
        log(userCredential.user!.uid);
        showSnackBar("Signup successful! Welcome ${userCredential.user!.email}");
      } on FirebaseAuthException catch (e) {
        showSnackBar("Signup failed: ${e.message}");
      }
    } else {
      showSnackBar("Please enter Username and Password");
    }
  
                    if (_companyNameController.text.isNotEmpty &&
                        _emailController.text.isNotEmpty &&
                        _addressController.text.isNotEmpty &&
                        _phoneController.text.isNotEmpty &&
                        _selectedBusinessType != null &&
                        _accountHolderController.text.isNotEmpty &&
                        _accountNumberController.text.isNotEmpty &&
                        _ifscController.text.isNotEmpty &&
                        _passwordController.text.isNotEmpty &&
                        _confirmPasswordController.text.isNotEmpty &&
                        _companyLicence != null &&
                        _identityProof != null &&
                        _bankProof != null) {
                      Map<String, dynamic> data = {
                        "name": _companyNameController.text,
                        "Email": _emailController.text,
                        "Address": _addressController.text,
                        "Phone Number": _phoneController.text,
                        "Account Holder Name": _accountHolderController.text,
                        "Account Number": _accountNumberController.text,
                        "IFSC code": _ifscController.text,
                        "Password Controller": _passwordController.text,
                        "Confirm Password": _confirmPasswordController.text,
                      };

                      await FirebaseFirestore.instance
                          .collection("CompanySignin")
                          .doc("${_emailController.text}")
                          .set(data);
                      // log("data fetched: ${res.data()}");
                      // log("doc id: ${res.id}");

                      _companyNameController.clear();
                      _emailController.clear();
                      _addressController.clear();
                      _phoneController.clear();
                      _accountHolderController.clear();
                      _accountHolderController.clear();
                      _ifscController.clear();
                      _passwordController.clear();
                      _confirmPasswordController.clear();

                      setState(() {});
                      log("data added for: ${_emailController.text}");
                    }

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => ProLoginPage()),
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryCyan,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 60,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "Register",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

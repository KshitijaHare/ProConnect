// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:procopy/model/offer_model.dart';

// class CreateOfferPage extends StatefulWidget {
//   const CreateOfferPage({super.key, required List offers});

//   @override
//   State<CreateOfferPage> createState() => _CreateOfferPageState();
// }

// class _CreateOfferPageState extends State<CreateOfferPage> {
//   final titleController = TextEditingController();
//   final descController = TextEditingController();
//   final dateController = TextEditingController();

//   File? selectedImage;
//   final ImagePicker _picker = ImagePicker();

//   Future<void> _pickImage(ImageSource source) async {
//     final pickedFile =
//         await _picker.pickImage(source: source, imageQuality: 85);
//     if (pickedFile != null) {
//       setState(() {
//         selectedImage = File(pickedFile.path);
//       });
//     }
//   }

//   void _saveOffer() {
//     if (titleController.text.isEmpty ||
//         descController.text.isEmpty ||
//         dateController.text.isEmpty ||
//         selectedImage == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("⚠ Please fill all fields and select an image")),
//       );
//       return;
//     }

//     offerList.insert(
//       0,
//       OfferModel(
//         title: titleController.text,
//         description: descController.text,
//         validTill: dateController.text,
//         isActive: true,
//         imageUrl: selectedImage!.path,
//       ),
//     );

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("✅ Offer added successfully!")),
//     );

//     Navigator.pop(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.cyan.shade50,
//       appBar: AppBar(
//         elevation: 0,
//         title: const Text("Create New Offer"),
//         centerTitle: true,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [const Color(0xFF00838F), Colors.teal],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             _buildTextField(titleController, "Offer Title", Icons.local_offer),
//             const SizedBox(height: 16),
//             _buildTextField(descController, "Description", Icons.text_snippet),
//             const SizedBox(height: 16),
//             _buildTextField(dateController, "Valid Till (YYYY-MM-DD)", Icons.date_range),
//             const SizedBox(height: 20),

//             // 🔹 Image Picker Buttons
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF00838F),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                   icon: const Icon(Icons.camera_alt, color: Colors.white),
//                   label: const Text("Camera", style: TextStyle(color: Colors.white)),
//                   onPressed: () => _pickImage(ImageSource.camera),
//                 ),
//                 const SizedBox(width: 16),
//                 ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.teal,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                   icon: const Icon(Icons.photo, color: Colors.white),
//                   label: const Text("Gallery", style: TextStyle(color: Colors.white)),
//                   onPressed: () => _pickImage(ImageSource.gallery),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 20),

//             // 🔹 Image Preview
//             if (selectedImage != null)
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(16),
//                 child: Image.file(
//                   selectedImage!,
//                   height: 180,
//                   width: double.infinity,
//                   fit: BoxFit.cover,
//                 ),
//               )
//             else
//               Container(
//                 height: 180,
//                 width: double.infinity,
//                 alignment: Alignment.center,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(16),
//                   color: Colors.grey.shade200,
//                   border: Border.all(color: const Color(0xFF00838F), width: 1.2),
//                 ),
//                 child: const Text(
//                   "No image selected",
//                   style: TextStyle(color: Colors.grey, fontSize: 16),
//                 ),
//               ),

//             const SizedBox(height: 30),

//             ElevatedButton.icon(
//               onPressed: _saveOffer,
//               icon: const Icon(Icons.check_circle_outline, color: Colors.white),
//               label: const Text(
//                 "Save Offer",
//                 style: TextStyle(fontSize: 18, color: Colors.white),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF00838F),
//                 padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 14),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 elevation: 6,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField(TextEditingController controller, String hint, IconData icon) {
//     return TextField(
//       controller: controller,
//       decoration: InputDecoration(
//         filled: true,
//         fillColor: Colors.white,
//         prefixIcon: Icon(icon, color: Colors.cyan),
//         hintText: hint,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: BorderSide.none,
//         ),
//       ),
//     );
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:procopy/model/offer_model.dart';

class CreateOfferPage extends StatefulWidget {
  const CreateOfferPage({super.key, required List offers});

  @override
  State<CreateOfferPage> createState() => _CreateOfferPageState();
}

class _CreateOfferPageState extends State<CreateOfferPage> {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final dateController = TextEditingController();

  File? selectedImage;
  final ImagePicker _picker = ImagePicker();

  /// ✅ Universal Image Picker (Mobile + Desktop)
  Future<void> _pickImage(ImageSource source) async {
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        final pickedFile = await _picker.pickImage(
          source: source,
          imageQuality: 85,
        );
        if (pickedFile != null) {
          setState(() {
            selectedImage = File(pickedFile.path);
          });
        }
      } else {
        // 💻 For Windows, macOS, Web
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
        );
        if (result != null && result.files.single.path != null) {
          setState(() {
            selectedImage = File(result.files.single.path!);
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("⚠ Error selecting image: $e")));
    }
  }

  /// ✅ Date Picker
  Future<void> _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), // from today onwards
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF00838F), // header color
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        dateController.text =
            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
      });
    }
  }

  void _saveOffer() {
    if (titleController.text.isEmpty ||
        descController.text.isEmpty ||
        dateController.text.isEmpty ||
        selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠ Please fill all fields and select an image"),
        ),
      );
      return;
    }

    offerList.insert(
      0,
      OfferModel(
        title: titleController.text,
        description: descController.text,
        validity: dateController.text,
        isActive: true,
        imagePath: selectedImage!.path,
        validTill: '',
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Offer added successfully!")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        elevation: 0,
        title: const Text("Create New Offer"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFF00838F), Colors.teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTextField(titleController, "Offer Title", Icons.local_offer),
            const SizedBox(height: 16),
            _buildTextField(descController, "Description", Icons.text_snippet),
            const SizedBox(height: 16),

            // ✅ Date Picker Field
            GestureDetector(
              onTap: _pickDate,
              child: AbsorbPointer(
                child: _buildTextField(
                  dateController,
                  "Valid Till (Select Date)",
                  Icons.date_range,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Image Picker Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (Platform.isAndroid || Platform.isIOS)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00838F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    label: const Text(
                      "Camera",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: () => _pickImage(ImageSource.camera),
                  ),
                if (Platform.isAndroid || Platform.isIOS)
                  const SizedBox(width: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: const Icon(Icons.photo, color: Colors.white),
                  label: const Text(
                    "Gallery",
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () => _pickImage(ImageSource.gallery),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 🔹 Image Preview
            if (selectedImage != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  selectedImage!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                height: 180,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey.shade200,
                  border: Border.all(
                    color: const Color(0xFF00838F),
                    width: 1.2,
                  ),
                ),
                child: const Text(
                  "No image selected",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: _saveOffer,
              icon: const Icon(Icons.check_circle_outline, color: Colors.white),
              label: const Text(
                "Save Offer",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00838F),
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: Colors.cyan),
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

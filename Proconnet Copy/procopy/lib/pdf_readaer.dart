import 'dart:developer';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

class PDFUploader extends StatefulWidget {
  const PDFUploader({super.key});

  @override
  State<PDFUploader> createState() => _PDFUploaderState();
}

class _PDFUploaderState extends State<PDFUploader> {
  File? _companyLicence;
  File? _identityProof;
  File? _bankProof;
  List<File> uploadedPDFs = [];

  // 🔹 Common function to pick document based on type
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
    }
  }

  // 🔹 File picker display widget
  Widget _buildFilePicker(String title, File? file, IconData icon, String type) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueAccent),
      title: Text(title),
      subtitle: file != null
          ? Text(path.basename(file.path))
          : const Text("No file selected"),
      trailing: IconButton(
        icon: const Icon(Icons.upload_file, color: Colors.green),
        onPressed: () => pickDocument(type),
      ),
    );
  }

  // 🔹 Show list of uploaded PDFs
  Widget buildUploadedPDFList(List<File> uploadedPDFs, BuildContext context) {
    if (uploadedPDFs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(left: 16.0, top: 8),
        child: Text("No PDFs uploaded yet."),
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
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            child: ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: Text(path.basename(pdfFile.path)),
              trailing: const Icon(Icons.visibility),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PDFViewerPage(pdfFile: pdfFile),
                  ),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload Documents"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilePicker("Company Licence", _companyLicence, Icons.picture_as_pdf, 'licence'),
            _buildFilePicker("Identity Proof", _identityProof, Icons.badge, 'identity'),
            _buildFilePicker("Bank Proof", _bankProof, Icons.account_balance, 'bank'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => pickDocument('uploadedPDF'),
              icon: const Icon(Icons.add),
              label: const Text("Add Additional PDF"),
            ),
            const SizedBox(height: 12),
            buildUploadedPDFList(uploadedPDFs, context),
          ],
        ),
      ),
    );
  }
}

class PDFViewerPage extends StatelessWidget {
  final File pdfFile;

  const PDFViewerPage({super.key, required this.pdfFile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(path.basename(pdfFile.path))),
      body: Center(
        child: Text(
          '📄 PDF Path:\n${pdfFile.path}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}

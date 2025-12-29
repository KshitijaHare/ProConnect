// import 'package:flutter/material.dart';
// import 'package:flutter_form_builder/flutter_form_builder.dart';
// import 'package:form_builder_image_picker/form_builder_image_picker.dart';
// import 'package:procopy/controller/Add_product_controller.dart';

// class ProductFormPage extends StatefulWidget {
//   const ProductFormPage({super.key});

//   @override
//   State<ProductFormPage> createState() => _ProductFormPageState();
// }

// class _ProductFormPageState extends State<ProductFormPage> {
//   final _formKey = GlobalKey<FormBuilderState>();
//   final ProductController _controller = ProductController();

//   final List<String> brands = ['Brand A', 'Brand B', 'Brand C'];
//   final List<String> categories = ['Beverages', 'Snacks', 'Groceries'];
//   final List<String> units = ['Piece', 'Box', 'Kg'];

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     // Define cyan colors
//     const primaryCyan = Color(0xFF00BCD4);
//     const lightCyan = Color(0xFFE0F7FA);

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FA),
//       appBar: AppBar(
//         title: const Text(
//           'Add Product',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         centerTitle: true,
//         backgroundColor: primaryCyan,
//         foregroundColor: Colors.white,
//         elevation: 4,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: FormBuilder(
//           key: _formKey,
//           child: Column(
//             children: [
//               Card(
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 elevation: 6,
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       FormBuilderImagePicker(
//                         name: 'product_image',
//                         decoration: const InputDecoration(
//                           labelText: 'Product Image',
//                           border: OutlineInputBorder(),
//                         ),
//                         maxImages: 1,
//                       ),
//                       const SizedBox(height: 20),
//                       _buildTextField('product_name', 'Product Name',
//                           Icons.shopping_bag_outlined, primaryCyan, lightCyan),
//                       _buildTextField(
//                           'sku', 'SKU / Barcode', Icons.qr_code_outlined, primaryCyan, lightCyan),
//                       _buildDropdown('brand', 'Brand', brands,
//                           Icons.store, primaryCyan, lightCyan),
//                       _buildDropdown('category', 'Category', categories,
//                           Icons.category_outlined, primaryCyan, lightCyan),
//                       _buildDropdown('unit', 'Unit', units,
//                           Icons.scale, primaryCyan, lightCyan),
//                       _buildTextField('price', 'Price', Icons.currency_rupee,
//                           primaryCyan, lightCyan,
//                           keyboardType: TextInputType.number),
//                       _buildTextField('pack_size', 'Pack Size / Quantity',
//                           Icons.inventory_2_outlined, primaryCyan, lightCyan,
//                           keyboardType: TextInputType.number),
//                       _buildTextField('inventory', 'Inventory Level',
//                           Icons.warehouse_outlined, primaryCyan, lightCyan,
//                           keyboardType: TextInputType.number),
//                       _buildTextField('description', 'Description',
//                           Icons.description_outlined, primaryCyan, lightCyan,
//                           maxLines: 3),
//                       _buildTextField('supplier', 'Supplier / Wholesaler',
//                           Icons.business_center_outlined, primaryCyan, lightCyan),
//                       _buildTextField('offer', 'Offer (optional)',
//                           Icons.local_offer_outlined, primaryCyan, lightCyan),
//                       const SizedBox(height: 10),
//                       FormBuilderSwitch(
//                         name: 'status',
//                         title: const Text('Active Status'),
//                         initialValue: true,
//                         decoration:
//                             const InputDecoration(border: InputBorder.none),
//                         activeColor: primaryCyan,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 onPressed: () {
//                   if (_formKey.currentState?.saveAndValidate() ?? false) {
//                     final formData = _formKey.currentState!.value;
//                     _controller.saveProduct(context, formData);
//                   } else {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('Please fill all required fields'),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                   }
//                 },
//                 icon: const Icon(Icons.save),
//                 label: const Text(
//                   'Save Product',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   padding:
//                       const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   backgroundColor: primaryCyan,
//                   foregroundColor: Colors.white,
//                   elevation: 6,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField(
//     String name,
//     String label,
//     IconData icon,
//     Color primaryColor,
//     Color fillColor, {
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: FormBuilderTextField(
//         name: name,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon, color: primaryColor),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//           filled: true,
//           fillColor: fillColor,
//         ),
//         keyboardType: keyboardType,
//         maxLines: maxLines,
//       ),
//     );
//   }

//   Widget _buildDropdown(
//     String name,
//     String label,
//     List<String> items,
//     IconData icon,
//     Color primaryColor,
//     Color fillColor,
//   ) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: FormBuilderDropdown<String>(
//         name: name,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon, color: primaryColor),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//           filled: true,
//           fillColor: fillColor,
//         ),
//         items: items
//             .map((item) => DropdownMenuItem(value: item, child: Text(item)))
//             .toList(),
//       ),
//     );
//   }
// }

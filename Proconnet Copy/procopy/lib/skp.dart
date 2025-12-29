// import 'package:flutter/material.dart';

// class StocksPage extends StatefulWidget {
//   const StocksPage({super.key});

//   @override
//   State<StocksPage> createState() => _StocksPageState();
// }

// class _StocksPageState extends State<StocksPage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = "";
//   String _filter = "All";

//   final List<Map<String, dynamic>> _stocks = [
//     {"name": "Laptop", "quantity": 25, "price": 1200.0},
//     {"name": "Smartphone", "quantity": 10, "price": 800.0},
//     {"name": "Headphones", "quantity": 60, "price": 150.0},
//     {"name": "Keyboard", "quantity": 5, "price": 90.0},
//     {"name": "Mouse", "quantity": 0, "price": 50.0},
//     {"name": "Monitor", "quantity": 12, "price": 300.0},
//     {"name": "Tablet", "quantity": 8, "price": 600.0},
//     {"name": "Smartwatch", "quantity": 15, "price": 200.0},
//   ];

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     List<Map<String, dynamic>> filteredStocks = _stocks.where((stock) {
//       final matchesSearch = stock["name"].toLowerCase().contains(
//         _searchQuery.toLowerCase(),
//       );
//       final matchesFilter = switch (_filter) {
//         "All" => true,
//         "Low Stock" => stock["quantity"] <= 10 && stock["quantity"] > 0,
//         "Out of Stock" => stock["quantity"] == 0,
//         _ => true,
//       };
//       return matchesSearch && matchesFilter;
//     }).toList();

//     int totalItems = _stocks.fold(0, (sum, s) => sum + s["quantity"] as int);
//     int lowStock = _stocks
//         .where((s) => s["quantity"] <= 10 && s["quantity"] > 0)
//         .length;
//     int outOfStock = _stocks.where((s) => s["quantity"] == 0).length;

//     return Scaffold(
//       backgroundColor: Colors.cyan[50],
//       appBar: AppBar(
//         backgroundColor: Colors.cyan[400],
//         title: const Text("Stocks", style: TextStyle(color: Colors.white)),
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: Colors.cyan[400],
//         onPressed: () => _showAddStockSheet(context),
//         child: const Icon(Icons.add, color: Colors.white),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             // Search
//             Row(
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: Container(
//                     height: 40,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(6),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.cyan.shade100,
//                           blurRadius: 3,
//                           spreadRadius: 1,
//                           offset: const Offset(1, 2),
//                         ),
//                       ],
//                     ),
//                     child: TextField(
//                       controller: _searchController,
//                       onChanged: (value) =>
//                           setState(() => _searchQuery = value),
//                       decoration: const InputDecoration(
//                         prefixIcon: Icon(Icons.search, color: Colors.cyan),
//                         hintText: "Search product...",
//                         border: InputBorder.none,
//                         contentPadding: EdgeInsets.only(top: 8),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   flex: 1,
//                   child: Container(
//                     height: 40,
//                     padding: const EdgeInsets.symmetric(horizontal: 4),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(6),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.cyan.shade100,
//                           blurRadius: 3,
//                           spreadRadius: 1,
//                           offset: const Offset(1, 2),
//                         ),
//                       ],
//                     ),
//                     // Filter Dropdown
//                     child: DropdownButtonHideUnderline(
//                       child: DropdownButton<String>(
//                         value: _filter,
//                         icon: const Icon(Icons.filter_alt, color: Colors.cyan),
//                         onChanged: (value) {
//                           setState(() => _filter = value!);
//                         },
//                         items: const [
//                           DropdownMenuItem(value: "All", child: Text("All")),
//                           DropdownMenuItem(
//                             value: "Low Stock",
//                             child: Text("Low Stock"),
//                           ),
//                           DropdownMenuItem(
//                             value: "Out of Stock",
//                             child: Text("Out of Stock"),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 20),

//             // Summary Cards
//             Wrap(
//               spacing: 8,
//               runSpacing: 8,
//               children: [
//                 StockSummaryCard(
//                   title: "Total Items",
//                   value: "$totalItems units",
//                   icon: Icons.inventory_2,
//                   color: Colors.blue,
//                 ),
//                 StockSummaryCard(
//                   title: "Low Stock",
//                   value: "$lowStock products",
//                   icon: Icons.warning_amber_rounded,
//                   color: Colors.orange,
//                 ),
//                 StockSummaryCard(
//                   title: "Out of Stock",
//                   value: "$outOfStock products",
//                   icon: Icons.cancel_outlined,
//                   color: Colors.red,
//                 ),
//               ],
//             ),

//             const SizedBox(height: 20),

//             // Stock List
//             filteredStocks.isEmpty
//                 ? const Text("No products found.")
//                 : ListView.builder(
//                     physics: const NeverScrollableScrollPhysics(),
//                     shrinkWrap: true,
//                     itemCount: filteredStocks.length,
//                     itemBuilder: (context, index) {
//                       final stock = filteredStocks[index];
//                       return Card(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         elevation: 2,
//                         child: ListTile(
//                           leading: CircleAvatar(
//                             backgroundColor: Colors.cyan.shade100,
//                             child: const Icon(
//                               Icons.inventory,
//                               color: const Color(0xFF00838F).withOpacity(0.1),
//                             ),
//                           ),
//                           title: Text(stock["name"]),
//                           subtitle: Text(
//                             "Quantity: ${stock["quantity"]} units",
//                           ),
//                           trailing: IconButton(
//                             icon: const Icon(Icons.edit, color: Colors.cyan),
//                             onPressed: () {
//                               _showEditStock(context, stock);
//                             },
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Bottom sheet for editing stock
//   void _showEditStock(BuildContext context, Map<String, dynamic> stock) {
//     showModalBottomSheet(
//       context: context,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         final TextEditingController qtyController = TextEditingController(
//           text: stock["quantity"].toString(),
//         );
//         return Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Center(
//                 child: Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                     color: Colors.grey[400],
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 15),
//               Text(
//                 "Edit Stock - ${stock["name"]}",
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: qtyController,
//                 keyboardType: TextInputType.number,
//                 decoration: const InputDecoration(
//                   labelText: "Quantity",
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.cyan[400],
//                   ),
//                   onPressed: () {
//                     setState(() {
//                       stock["quantity"] =
//                           int.tryParse(qtyController.text) ?? stock["quantity"];
//                     });
//                     Navigator.pop(context);
//                   },
//                   icon: const Icon(Icons.save),
//                   label: const Text("Save"),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // Bottom sheet for adding new stock
//   void _showAddStockSheet(BuildContext context) {
//     final _formKey = GlobalKey<FormState>();
//     final TextEditingController nameController = TextEditingController();
//     final TextEditingController qtyController = TextEditingController();
//     final TextEditingController priceController = TextEditingController();

//     showModalBottomSheet(
//       isScrollControlled: true,
//       context: context,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) => Padding(
//         padding: EdgeInsets.only(
//           left: 20,
//           right: 20,
//           top: 20,
//           bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//         ),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 "Add Stock",
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 15),
//               TextFormField(
//                 controller: nameController,
//                 decoration: const InputDecoration(labelText: "Product Name"),
//                 validator: (value) => value == null || value.isEmpty
//                     ? "Enter product name"
//                     : null,
//               ),
//               const SizedBox(height: 10),
//               TextFormField(
//                 controller: qtyController,
//                 decoration: const InputDecoration(labelText: "Quantity"),
//                 keyboardType: TextInputType.number,
//                 validator: (value) =>
//                     value == null || value.isEmpty ? "Enter quantity" : null,
//               ),
//               const SizedBox(height: 10),
//               TextFormField(
//                 controller: priceController,
//                 decoration: const InputDecoration(labelText: "Price"),
//                 keyboardType: TextInputType.number,
//                 validator: (value) =>
//                     value == null || value.isEmpty ? "Enter price" : null,
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.cyan[400],
//                 ),
//                 onPressed: () {
//                   if (_formKey.currentState!.validate()) {
//                     setState(() {
//                       // Add new stock at the top
//                       _stocks.insert(0, {
//                         "name": nameController.text,
//                         "quantity": int.tryParse(qtyController.text) ?? 0,
//                         "price": double.tryParse(priceController.text) ?? 0.0,
//                       });
//                     });
//                     Navigator.pop(context);
//                   }
//                 },
//                 child: const Text("Add Stock"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Summary Card Widget
// class StockSummaryCard extends StatelessWidget {
//   final String title;
//   final String value;
//   final IconData icon;
//   final Color color;

//   const StockSummaryCard({
//     super.key,
//     required this.title,
//     required this.value,
//     required this.icon,
//     required this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 180,
//       child: Container(
//         margin: const EdgeInsets.all(4),
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         height: 110,
//         decoration: BoxDecoration(
//           color: Colors.cyan[300],
//           borderRadius: BorderRadius.circular(10),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.cyan.shade100,
//               blurRadius: 3,
//               spreadRadius: 1,
//               offset: const Offset(1, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 32, color: color),
//             const SizedBox(height: 6),
//             Text(
//               title,
//               style: const TextStyle(color: Colors.white, fontSize: 14),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 3),
//             Text(
//               value,
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

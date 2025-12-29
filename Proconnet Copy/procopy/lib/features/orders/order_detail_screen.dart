// import 'package:flutter/material.dart';

// class OrderDetailScreen extends StatelessWidget {
//   const OrderDetailScreen({super.key, required String orderId});

//   @override
//   Widget build(BuildContext context) {
//     final id = (context).pathParameters['id'] ?? '0';
//     return Scaffold(
//       appBar: AppBar(title: Text('Order #$id')),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           Card(
//             child: ListTile(
//               leading: const Icon(Icons.receipt_long_outlined),
//               title: const Text('ORD-241000'),
//               subtitle: const Text('Delivered'),
//               trailing: const Text('₹520'),
//             ),
//           ),
//           const SizedBox(height: 12),
//           Card(
//             child: Column(
//               children: List.generate(3, (i) {
//                 return ListTile(
//                   leading: const Icon(Icons.inventory_2_outlined),
//                   title: Text('Product ${i + 1}'),
//                   trailing: const Text('x2'),
//                 );
//               }),
//             ),
//           ),
//           const SizedBox(height: 12),
//           FilledButton.icon(
//             onPressed: () {},
//             icon: const Icon(Icons.picture_as_pdf_outlined),
//             label: const Text('Download invoice'),
//           )
//         ],
//       ),
//     );
//   }
// }

// extension on BuildContext {
//   get pathParameters => null;
// }

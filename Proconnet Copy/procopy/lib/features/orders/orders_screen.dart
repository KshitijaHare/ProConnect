// import 'package:flutter/material.dart';
// import '../../core/widgets/shimmer_list.dart';

// class OrdersScreen extends StatefulWidget {
//   const OrdersScreen({super.key});

//   @override
//   State<OrdersScreen> createState() => _OrdersScreenState();
// }

// class _OrdersScreenState extends State<OrdersScreen> {
//   bool loading = true;
//   List<Map<String, dynamic>> data = [];

//   @override
//   void initState() {
//     super.initState();
//     Future.delayed(const Duration(milliseconds: 900), () {
//       setState(() {
//         loading = false;
//         data = List.generate(12, (i) {
//           return {
//             'id': '$i',
//             'code': 'ORD-24${1000 + i}',
//             'status': i.isEven ? 'Delivered' : 'Pending',
//             'amount': 340 + i * 12,
//           };
//         });
//       });
//     });
//   }

//   Color _statusColor(String s) {
//     switch (s) {
//       case 'Delivered':
//         return Colors.green.shade600;
//       case 'Pending':
//         return Colors.orange.shade700;
//       default:
//         return Colors.grey.shade700;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Orders')),
//       body:
//           loading
//               ? const Padding(padding: EdgeInsets.all(16), child: ShimmerList())
//               : ListView.separated(
//                 padding: const EdgeInsets.all(16),
//                 itemCount: data.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 12),
//                 itemBuilder: (context, i) {
//                   final o = data[i];
//                   return ListTile(
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                     tileColor: Colors.white,
//                     title: Text(o['code']),
//                     subtitle: Text(
//                       o['status'],
//                       style: TextStyle(color: _statusColor(o['status'])),
//                     ),
//                     trailing: Text('₹${o['amount']}'),
//                     onTap: () => ('/order/${o['id']}'),
//                   );
//                 },
//               ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {},
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

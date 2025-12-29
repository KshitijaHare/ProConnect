// import 'package:flutter/material.dart';
// import '../controller/offer_controller.dart';
// import '../model/offer_model.dart';

// class WholesalerOfferPage extends StatelessWidget {
//   final OfferController controller = OfferController();

//   WholesalerOfferPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final offers = controller.getOffers();

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Exclusive Offers"),
//         backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
//       ),
//       body: ListView.builder(
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         itemCount: offers.length,
//         itemBuilder: (context, index) {
//           final OfferModel offer = offers[index];
//           return Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             child: Card(
//               color: Colors.cyan.shade50,
//               elevation: 3,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               child: Column(
//                 children: [
//                   ClipRRect(
//                     borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                     child: Image.asset(
//                       offer.imagePath,
//                       width: double.infinity,
//                       height: 140,
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.all(14),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(offer.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                         const SizedBox(height: 6),
//                         Text(offer.description),
//                         const SizedBox(height: 10),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text("💸 ${offer.discountPercent}% OFF", style: const TextStyle(fontWeight: FontWeight.bold)),
//                             Text(offer.validity, style: const TextStyle(color: Colors.grey)),
//                           ],
//                         ),
//                         const SizedBox(height: 10),
//                         ElevatedButton.icon(
//                           onPressed: () {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 content: Text("Applied offer: ${offer.title}"),
//                                 backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
//                               ),
//                             );
//                           },
//                           icon: const Icon(Icons.local_offer),
//                           label: const Text("Apply Offer"),
//                           style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

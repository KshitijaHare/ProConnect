// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// class DashboardPage extends StatefulWidget {
//   const DashboardPage({super.key});

//   @override
//   State<DashboardPage> createState() => _DashboardPageState();
// }

// class _DashboardPageState extends State<DashboardPage> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Agency Dashboard"),
//         backgroundColor: Colors.cyan,
//         elevation: 0,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // _buildDashboardHeader(),
//             // const SizedBox(height: 16),
//             _buildDashboardGrid(),
//             const SizedBox(height: 20),
//             _buildChartSection(), // 📈 Sales Analytics Chart
//             const SizedBox(height: 20),
//             _buildRecentOrders(),
//           ],
//         ),
//       ),
//     );
//   }

//   // //  Dashboard Header
//   // Widget _buildDashboardHeader() {
//   //   return Row(
//   //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   //     children: [
//   //       const Text(
//   //         "Welcome back, Agent!",
//   //         style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//   //       ),
//   //       ElevatedButton.icon(
//   //         onPressed: () {},
//   //         icon: const Icon(Icons.add_circle_outline),
//   //         label: const Text("Add New Project"),
//   //         style: ElevatedButton.styleFrom(
//   //           backgroundColor: Colors.cyan,
//   //           foregroundColor: Colors.white,
//   //         ),
//   //       ),
//   //     ],
//   //   );
//   // }

//   //  Dashboard Grid with Action Buttons
//   Widget _buildDashboardGrid() {
//     final List<Map<String, dynamic>> dashboardCards = [
//       {
//         "title": "Active Projects",
//         "value": "12",
//         "icon": Icons.work_outline,
//         "color": Colors.cyan,
//         "action": "View",
//       },
//       {
//         "title": "Total Revenue",
//         "value": "\$45,200",
//         "icon": Icons.monetization_on_outlined,
//         "color": Colors.green,
//         "action": "Details",
//       },
//       {
//         "title": "Pending Tasks",
//         "value": "8",
//         "icon": Icons.pending_actions_outlined,
//         "color": Colors.orange,
//         "action": "Review",
//       },
//       {
//         "title": "New Clients",
//         "value": "5",
//         "icon": Icons.person_add_alt_1_outlined,
//         "color": Colors.purple,
//         "action": "Manage",
//       },
//     ];

//     return GridView.builder(
//       itemCount: dashboardCards.length,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         crossAxisSpacing: 14,
//         mainAxisSpacing: 14,
//         childAspectRatio: 1.1,
//       ),
//       itemBuilder: (context, index) {
//         final card = dashboardCards[index];
//         return Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.withOpacity(0.2),
//                 blurRadius: 6,
//                 offset: const Offset(2, 3),
//               ),
//             ],
//           ),
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   CircleAvatar(
//                     backgroundColor: card["color"].withOpacity(0.15),
//                     child: Icon(card["icon"], color: card["color"]),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       card["title"],
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               Text(
//                 card["value"],
//                 style: TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   color: card["color"],
//                 ),
//               ),
//               Align(
//                 alignment: Alignment.bottomRight,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text("${card["action"]} clicked")),
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: card["color"],
//                     minimumSize: const Size(90, 36),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   child: Text(card["action"]),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // Sales Analytics Chart Section
//   Widget _buildChartSection() {
//     return Container(
//       margin: const EdgeInsets.only(top: 20),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.cyan.shade100,
//             blurRadius: 6,
//             spreadRadius: 1,
//             offset: const Offset(1, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Sales Analytics",
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           SizedBox(
//             height: 200,
//             child: LineChart(
//               LineChartData(
//                 gridData: FlGridData(show: true),
//                 titlesData: FlTitlesData(
//                   bottomTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       getTitlesWidget: (value, _) {
//                         const months = [
//                           'Jan',
//                           'Feb',
//                           'Mar',
//                           'Apr',
//                           'May',
//                           'Jun',
//                         ];
//                         return Text(
//                           months[value.toInt() % months.length],
//                           style: const TextStyle(fontSize: 10),
//                         );
//                       },
//                     ),
//                   ),
//                   leftTitles: AxisTitles(
//                     sideTitles: SideTitles(showTitles: true),
//                   ),
//                 ),
//                 borderData: FlBorderData(show: false),
//                 lineBarsData: [
//                   LineChartBarData(
//                     isCurved: true,
//                     color: Colors.cyan,
//                     barWidth: 3,
//                     belowBarData: BarAreaData(
//                       show: true,
//                       color: Colors.cyan.shade100,
//                     ),
//                     spots: const [
//                       FlSpot(0, 2),
//                       FlSpot(1, 3.5),
//                       FlSpot(2, 4),
//                       FlSpot(3, 5.8),
//                       FlSpot(4, 4.5),
//                       FlSpot(5, 6),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Recent Orders Section
//   Widget _buildRecentOrders() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.15),
//             blurRadius: 6,
//             spreadRadius: 1,
//             offset: const Offset(1, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             " Recent Orders",
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           const Divider(),
//           ListTile(
//             leading: const Icon(
//               Icons.shopping_bag_outlined,
//               color: Colors.cyan,
//             ),
//             title: const Text("Website Design Package"),
//             subtitle: const Text("Client: Acme Corp"),
//             trailing: Text(
//               "\$1200",
//               style: TextStyle(
//                 color: Colors.green.shade600,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           ListTile(
//             leading: const Icon(
//               Icons.shopping_bag_outlined,
//               color: Colors.cyan,
//             ),
//             title: const Text("SEO Optimization"),
//             subtitle: const Text("Client: Nova Tech"),
//             trailing: Text(
//               "\$850",
//               style: TextStyle(
//                 color: Colors.green.shade600,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }  
// //                    ),
// //                       title: const Text(
// //                         "Delete Account",
// //                         style: TextStyle(color: Colors.red),
// //                       ),
// //                       subtitle: const Text("Permanently remove your account"),
// //                       onTap: () {
// //                         ScaffoldMessenger.of(context).showSnackBar(
// //                           const SnackBar(
// //                             content: Text("Delete Account clicked"),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                   ],
// //                 ),
// //               ),

// //               const SizedBox(height: 30),

//               // //  Notification Settings Section
//               // const Text(
//               //   "Notification Settings",
//               //   style: TextStyle(
//               //     fontSize: 18,
//               //     fontWeight: FontWeight.bold,
//               //     color: Colors.cyan,
//               //   ),
//               // ),
//               // const SizedBox(height: 10),
//               // Card(
//               //   elevation: 3,
//               //   shape: RoundedRectangleBorder(
//               //     borderRadius: BorderRadius.circular(10),
//               //   ),
//               //   child: Column(
//               //     children: [
//               //       SwitchListTile(
//               //         title: const Text("Email Notifications"),
//               //         subtitle:
//               //             const Text("Receive updates via email"),
//               //         value: true,
//               //         activeColor: Colors.cyan,
//               //         onChanged: (val) {
//               //           // Handle toggle
//               //         },
//               //       ),
//               //       const Divider(height: 1),
//               //       SwitchListTile(
//               //         title: const Text("Push Notifications"),
//               //         subtitle:
//               //             const Text("Receive updates via push notifications"),
//               //         value: false,
//               //         activeColor: Colors.cyan,
//               //         onChanged: (val) {
//               //           // Handle toggle
//               //         },
//               //       ),
//               //       const Divider(height: 1),
//               //       SwitchListTile(
//               //         title: const Text("SMS Notifications"),
//               //         subtitle:
//               //             const Text("Receive updates via SMS"),
//               //         value: true,
//               //         activeColor: Colors.cyan,
//               //         onChanged: (val) {
//               //           // Handle toggle
//               //         },
//               //       ),
//               //     ],
//               //   ),
//               // ),

// //               const SizedBox(height: 30),

// //               //  Theme Settings Section
// //               const Text(
// //                 "Theme Settings",
// //                 style: TextStyle(
// //                   fontSize: 18,
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.cyan,
// //                 ),
// //               ),
// //               const SizedBox(height: 10),
// //               Card(
// //                 elevation: 3,
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(10),
// //                 ),
// //                 child: Column(
// //                   children: [
// //                     RadioListTile<String>(
// //                       title: const Text("Light Theme"),
// //                       value: "light",
// //                       groupValue: "light",  // Replace with actual state variable
// //                       activeColor: Colors.cyan,
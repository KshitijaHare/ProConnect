// // import 'package:flutter/material.dart';
// // import 'package:google_generative_ai/google_generative_ai.dart';

// // class ProConnectChatBot extends StatefulWidget {
// //   const ProConnectChatBot({super.key});

// //   @override
// //   State<ProConnectChatBot> createState() => _ProConnectChatBotState();
// // }

// // class _ProConnectChatBotState extends State<ProConnectChatBot> {
// //   final TextEditingController _controller = TextEditingController();
// //   final List<Map<String, String>> _messages = [
// //     {
// //       "sender": "bot",
// //       "text": "👋 Hello! I’m your ProConnect assistant.\nI can help you with orders, clients, supply chain updates, and business queries."
// //     }
// //   ];

// //   // 🔑 Replace with your valid Gemini API key
// //   final String apiKey = "AIzaSyBleH4h0vdc1QHm8GPr2WARySXURMdhEhg";

// //   final List<String> validKeywords = [
// //     "order",
// //     "product",
// //     "client",
// //     "supplier",
// //     "inventory",
// //     "stock",
// //     "delivery",
// //     "supply chain",
// //     "invoice",
// //     "sales",
// //     "purchase",
// //     "payment",
// //     "transaction",
// //     "business",
// //     "retailer",
// //     "wholesaler",
// //     "analytics",
// //   ];

// //   bool _isValidQuery(String text) {
// //     final lower = text.toLowerCase();
// //     return validKeywords.any((kw) => lower.contains(kw));
// //   }

// //   Future<void> _sendMessage(String text, {bool isSuggestion = false}) async {
// //     if (text.isEmpty) return;

// //     setState(() {
// //       _messages.add({"sender": "user", "text": text});
// //     });
// //     _controller.clear();

// //     if (!_isValidQuery(text)) {
// //       setState(() {
// //         _messages.add({
// //           "sender": "bot",
// //           "text":
// //               "⚠️ Please ask something related to your business — such as products, clients, supply chain, or transactions."
// //         });
// //       });
// //       return;
// //     }

// //     try {
// //       final model = GenerativeModel(model: "gemini-1.5-flash", apiKey: apiKey);
// //       final response = await model.generateContent([Content.text(text)]);

// //       final reply =
// //           response.text ?? "Sorry, I couldn’t process that. Please try again.";

// //       setState(() {
// //         _messages.add({"sender": "bot", "text": reply});
// //       });
// //     } catch (e) {
// //       setState(() {
// //         _messages.add({
// //           "sender": "bot",
// //           "text": "❌ Error: $e\nPlease check your connection or API key.",
// //         });
// //       });
// //     }
// //   }

// //   Widget _buildMessage(Map<String, String> msg) {
// //     bool isUser = msg["sender"] == "user";
// //     return Align(
// //       alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
// //       child: Container(
// //         margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
// //         padding: const EdgeInsets.all(14),
// //         constraints: const BoxConstraints(maxWidth: 280),
// //         decoration: BoxDecoration(
// //           gradient: isUser
// //               ? const LinearGradient(
// //                   colors: [Color(0xFF00BCD4), Color(0xFF4DD0E1)],
// //                   begin: Alignment.topLeft,
// //                   end: Alignment.bottomRight,
// //                 )
// //               : const LinearGradient(
// //                   colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
// //                   begin: Alignment.topLeft,
// //                   end: Alignment.bottomRight,
// //                 ),
// //           borderRadius: BorderRadius.only(
// //             topLeft: const Radius.circular(18),
// //             topRight: const Radius.circular(18),
// //             bottomLeft: Radius.circular(isUser ? 18 : 0),
// //             bottomRight: Radius.circular(isUser ? 0 : 18),
// //           ),
// //           boxShadow: [
// //             BoxShadow(
// //               color: Colors.black.withOpacity(0.05),
// //               blurRadius: 6,
// //               offset: const Offset(2, 3),
// //             ),
// //           ],
// //         ),
// //         child: Text(
// //           msg["text"]!,
// //           style: TextStyle(
// //             color: isUser ? Colors.white : Colors.black87,
// //             fontSize: 15,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSuggestionChips() {
// //     final suggestions = [
// //       "Show me today’s orders",
// //       "Check supplier status",
// //       "List top-selling products",
// //       "Pending payments overview",
// //     ];

// //     return Wrap(
// //       spacing: 8,
// //       children: suggestions.map((s) {
// //         return ActionChip(
// //           backgroundColor: Colors.cyan.shade50,
// //           label: Text(s, style: const TextStyle(color: Colors.cyan)),
// //           onPressed: () => _sendMessage(s, isSuggestion: true),
// //         );
// //       }).toList(),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text("ProConnect Chatbot 🤖"),
// //         flexibleSpace: Container(
// //           decoration: const BoxDecoration(
// //             gradient: LinearGradient(
// //               colors: [Color(0xFF00BCD4), Color(0xFF4DD0E1)],
// //               begin: Alignment.topLeft,
// //               end: Alignment.bottomRight,
// //             ),
// //           ),
// //         ),
// //       ),
// //       body: Column(
// //         children: [
// //           Padding(
// //             padding: const EdgeInsets.all(10),
// //             child: _buildSuggestionChips(),
// //           ),
// //           Expanded(
// //             child: ListView.builder(
// //               padding: const EdgeInsets.symmetric(vertical: 10),
// //               itemCount: _messages.length,
// //               itemBuilder: (context, index) {
// //                 return _buildMessage(_messages[index]);
// //               },
// //             ),
// //           ),
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// //             decoration: BoxDecoration(
// //               color: Colors.white,
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: Colors.black.withOpacity(0.08),
// //                   blurRadius: 6,
// //                   offset: const Offset(0, -2),
// //                 ),
// //               ],
// //             ),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: TextField(
// //                     controller: _controller,
// //                     decoration: InputDecoration(
// //                       hintText: "Type your business query...",
// //                       hintStyle: TextStyle(color: Colors.grey.shade500),
// //                       border: InputBorder.none,
// //                     ),
// //                   ),
// //                 ),
// //                 IconButton(
// //                   icon: const Icon(Icons.send, color: Colors.cyan),
// //                   onPressed: () => _sendMessage(_controller.text),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }


// import 'package:flutter/material.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';

// class ProConnectChatBot extends StatefulWidget {
//   const ProConnectChatBot({super.key});

//   @override
//   State<ProConnectChatBot> createState() => _ProConnectChatBotState();
// }

// class _ProConnectChatBotState extends State<ProConnectChatBot> {
//   final TextEditingController _controller = TextEditingController();

//   // Stores messages (bot + user)
//   final List<Map<String, String>> _messages = [
//     {
//       "sender": "bot",
//       "text":
//           "👋 Hello! I’m your ProConnect Assistant.\nYou can ask me anything — business-related or general queries!"
//     }
//   ];

//   // 🔑 Your Gemini API key
//   final String apiKey = "AIzaSyBleH4h0vdc1QHm8GPr2WARySXURMdhEhg";

//   Future<void> _sendMessage(String text) async {
//     if (text.trim().isEmpty) return;

//     setState(() {
//       _messages.add({"sender": "user", "text": text});
//     });
//     _controller.clear();

//     try {
//       final model = GenerativeModel(model: "gemini-1.5-flash", apiKey: apiKey);
//       final response = await model.generateContent([Content.text(text)]);

//       final reply =
//           response.text ?? "🤖 Sorry, I couldn’t process that. Please try again.";

//       setState(() {
//         _messages.add({"sender": "bot", "text": reply});
//       });
//     } catch (e) {
//       setState(() {
//         _messages.add({
//           "sender": "bot",
//           "text": "❌ Error: $e\nPlease check your connection or API key."
//         });
//       });
//     }
//   }

//   Widget _buildMessage(Map<String, String> msg) {
//     bool isUser = msg["sender"] == "user";
//     return Align(
//       alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
//         padding: const EdgeInsets.all(14),
//         constraints: const BoxConstraints(maxWidth: 280),
//         decoration: BoxDecoration(
//           gradient: isUser
//               ? const LinearGradient(
//                   colors: [Color(0xFF00BCD4), Color(0xFF4DD0E1)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 )
//               : const LinearGradient(
//                   colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//           borderRadius: BorderRadius.only(
//             topLeft: const Radius.circular(18),
//             topRight: const Radius.circular(18),
//             bottomLeft: Radius.circular(isUser ? 18 : 0),
//             bottomRight: Radius.circular(isUser ? 0 : 18),
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 6,
//               offset: const Offset(2, 3),
//             ),
//           ],
//         ),
//         child: Text(
//           msg["text"]!,
//           style: TextStyle(
//             color: isUser ? Colors.white : Colors.black87,
//             fontSize: 15,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSuggestionChips() {
//     final suggestions = [
//       "Show me today’s orders",
//       "List top-selling products",
//       "Check supplier status",
//       "Explain what is AI",
//       "Tell me a joke 😄"
//     ];

//     return Wrap(
//       spacing: 8,
//       children: suggestions.map((s) {
//         return ActionChip(
//           backgroundColor: Colors.cyan.shade50,
//           label: Text(s, style: const TextStyle(color: Colors.cyan)),
//           onPressed: () => _sendMessage(s),
//         );
//       }).toList(),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("ProConnect Chatbot 🤖"),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF00BCD4), Color(0xFF4DD0E1)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(10),
//             child: _buildSuggestionChips(),
//           ),
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               itemCount: _messages.length,
//               itemBuilder: (context, index) {
//                 return _buildMessage(_messages[index]);
//               },
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.08),
//                   blurRadius: 6,
//                   offset: const Offset(0, -2),
//                 ),
//               ],
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _controller,
//                     decoration: InputDecoration(
//                       hintText: "Ask me anything...",
//                       hintStyle: TextStyle(color: Colors.grey.shade500),
//                       border: InputBorder.none,
//                     ),
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.send, color: Colors.cyan),
//                   onPressed: () => _sendMessage(_controller.text),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

class OrderCard extends StatelessWidget {
  final String orderID;
  final String customerName;
  final String status;
  final VoidCallback onTap;

  const OrderCard({
    super.key,
    required this.orderID,
    required this.customerName,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = status == 'Pending' ? Colors.blue[600]! : Colors.green;

    return InkWell(
      onTap: onTap,
      child: Card(
        child: ListTile(
          leading: Icon(Icons.receipt, color: Colors.blue[700]),
          title: Text(orderID, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Customer: $customerName'),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(status, style: const TextStyle(color: Colors.white)),
          ),
        ),
      ),
    );
  }
}

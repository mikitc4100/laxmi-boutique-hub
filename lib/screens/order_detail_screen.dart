import 'dart:io';

import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../services/database_service.dart';
import 'new_order_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderDetailScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Map<String, dynamic> orderMap;

  @override
  void initState() {
    super.initState();
    orderMap = Map<String, dynamic>.from(widget.order);
  }

  OrderModel get order => OrderModel.fromMap(orderMap);

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, "0")}/"
        "${date.month.toString().padLeft(2, "0")}/${date.year}";
  }

  String formatMoney(double amount) {
    return "\u20B9 ${amount.toStringAsFixed(0)}";
  }

  Future<void> editOrder() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NewOrderScreen(order: orderMap),
      ),
    );

    if (changed == true) {
      final updated = DatabaseService.getOrderBox().get(order.orderId);
      if (updated is Map) {
        setState(() {
          orderMap = Map<String, dynamic>.from(updated);
        });
      }
    }
  }

  Future<void> deleteOrder() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Order"),
          content: const Text("Are you sure you want to delete this order?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    await DatabaseService.getOrderBox().delete(order.orderId);

    if (!mounted) {
      return;
    }

    Navigator.pop(context, true);
  }

  Future<void> updateStatus(String status) async {
    final updated = Map<String, dynamic>.from(orderMap);
    updated["status"] = status;
    await DatabaseService.getOrderBox().put(order.orderId, updated);

    setState(() {
      orderMap = updated;
    });
  }

  Widget buildInfoTile(String title, String value, IconData icon) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.pink),
      title: Text(title),
      subtitle: Text(value.isEmpty ? "-" : value),
    );
  }

  Widget buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget buildDesignItem(OrderDesignItem design) {
    final file = File(design.path);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: file.existsSync()
                ? Image.file(
                    file,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 64,
                    height: 64,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image_not_supported),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  design.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "${formatMoney(design.price)} x ${design.quantity}",
                ),
              ],
            ),
          ),
          Text(
            formatMoney(design.total),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget buildPaymentRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentOrder = order;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
        backgroundColor: Colors.pink,
        actions: [
          IconButton(
            tooltip: "Edit Order",
            icon: const Icon(Icons.edit),
            onPressed: editOrder,
          ),
          IconButton(
            tooltip: "Delete Order",
            icon: const Icon(Icons.delete),
            onPressed: deleteOrder,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildSection(
              title: "Customer",
              children: [
                buildInfoTile(
                  "Name",
                  currentOrder.customerName,
                  Icons.person,
                ),
                buildInfoTile("Mobile", currentOrder.mobile, Icons.phone),
                buildInfoTile(
                  "Address",
                  currentOrder.address,
                  Icons.location_on,
                ),
              ],
            ),
            buildSection(
              title: "Order",
              children: [
                buildInfoTile(
                  "Order ID",
                  currentOrder.orderId,
                  Icons.confirmation_number,
                ),
                buildInfoTile(
                  "Order Date",
                  formatDate(currentOrder.orderDate),
                  Icons.calendar_today,
                ),
                buildInfoTile(
                  "Delivery Date",
                  formatDate(currentOrder.deliveryDate),
                  Icons.event,
                ),
                DropdownButtonFormField<String>(
                  value: currentOrder.status,
                  decoration: const InputDecoration(
                    labelText: "Status",
                    border: OutlineInputBorder(),
                  ),
                  items: const ["Pending", "Ready", "Delivered"].map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      updateStatus(value);
                    }
                  },
                ),
              ],
            ),
            buildSection(
              title: "Selected Designs",
              children: currentOrder.designs.isEmpty
                  ? [const Text("No designs added")]
                  : currentOrder.designs.map(buildDesignItem).toList(),
            ),
            buildSection(
              title: "Payment Summary",
              children: [
                buildPaymentRow(
                  "Subtotal",
                  formatMoney(currentOrder.subtotal),
                ),
                buildPaymentRow(
                  "Discount",
                  formatMoney(currentOrder.discount),
                ),
                buildPaymentRow(
                  "Advance",
                  formatMoney(currentOrder.advance),
                ),
                const Divider(),
                buildPaymentRow(
                  "Remaining Balance",
                  formatMoney(currentOrder.balance),
                  bold: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

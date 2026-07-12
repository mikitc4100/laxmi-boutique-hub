import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart'; // [IMPORT]: व्हाट्सएप विंडो ओपन करने के लिए यूआरएल लॉन्चर 🌐

import '../models/measurement_model.dart';
import '../models/order_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart'; // [IMPORT]: अपनी अपडेटेड नोटिफिकेशन सर्विस इम्पोर्ट की 📩
import 'measurement_screen.dart';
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

  // Premium Luxury Color Palette 🖤 ⚜️
  static const Color goldColor = Color(0xFFD4AF37);
  static const Color darkBg = Color(0xFF121212);
  static const Color cardBg = Color(0xFF1E1E1E);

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

  Future<void> sendWhatsAppReceipt() async {
    // व्हाट्सएप लिंक जनरेट करना और उसे फ़ोन के ब्राउज़र/व्हाट्सएप ऐप में लॉन्च करना 📲
    final urlString = NotificationService.instance.getWhatsAppUrl(order.mobile, orderMap);
    final uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not launch WhatsApp. Please check if it is installed.")),
        );
      }
    }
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
          backgroundColor: cardBg,
          title: const Text("Delete Order", style: TextStyle(color: Colors.white)),
          content: const Text("Are you sure you want to delete this order?", style: TextStyle(color: Colors.grey)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel", style: TextStyle(color: goldColor)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    await DatabaseService.getOrderBox().delete(order.orderId);
    if (!mounted) return;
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
      leading: Icon(icon, color: goldColor),
      title: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
      subtitle: Text(value.isEmpty ? "-" : value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  Widget buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      color: cardBg,
      elevation: 0,
     shape: RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(12),
  side: BorderSide(color: goldColor.withOpacity(0.2)),
),

      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: goldColor)),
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
        color: darkBg,
        border: Border.all(color: goldColor.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: file.existsSync()
                ? Image.file(file, width: 64, height: 64, fit: BoxFit.cover)
                : Container(
                    width: 64,
                    height: 64,
                    color: cardBg,
                    child: const Icon(Icons.image_not_supported, color: goldColor),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(design.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text("${formatMoney(design.price)} x ${design.quantity}", style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          Text(formatMoney(design.total), style: const TextStyle(fontWeight: FontWeight.bold, color: goldColor)),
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
          Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: bold ? goldColor : Colors.white70)),
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: bold ? goldColor : Colors.white)),
        ],
      ),
    );
  }

  Future<void> navigateToMeasurements(String orderId, String customerMobile) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MeasurementScreen(orderId: orderId, customerMobile: customerMobile),
      ),
    );
    if (changed == true) {
      setState(() {});
    }
  }
  Widget buildMeasurementSection(BuildContext context, String orderId, String mobile) {
    return FutureBuilder(
      future: Hive.openBox('measurements'),
      builder: (context, AsyncSnapshot boxSnapshot) {
        if (!boxSnapshot.hasData) {
          return const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator(color: goldColor)));
        }
        
        final box = boxSnapshot.data as Box;
        final savedData = box.get(orderId);

        if (savedData != null) {
          final Map<dynamic, dynamic> map = Map<dynamic, dynamic>.from(savedData);
          return Card(
            color: cardBg,
           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: goldColor.withOpacity(0.3))),
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('📐 Measurements (${map['garmentType']})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: goldColor)),
                      IconButton(icon: const Icon(Icons.edit, color: goldColor), onPressed: () => navigateToMeasurements(orderId, mobile))
                    ],
                  ),
                  const Divider(color: goldColor, thickness: 0.3),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 20,
                    runSpacing: 12,
                    children: map.entries
                        .where((e) => e.key != 'garmentType' && e.key != 'notes' && e.value != null && e.value.toString().trim() != '')
                        .map((entry) {
                      return SizedBox(
                        width: 100,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.key.toString().toUpperCase(), style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text('${entry.value}"', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  if (map['notes'] != null && map['notes'].toString().trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Describe Design / Special Notes:', style: TextStyle(fontSize: 12, color: goldColor, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(map['notes'].toString(), style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.white70)),
                  ]
                ],
              ),
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: goldColor.withOpacity(0.3), style: BorderStyle.solid, width: 1.5)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.straighten_rounded, size: 40, color: goldColor),
              const SizedBox(height: 12),
              const Text('No measurements attached to this order yet.', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.white70)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => navigateToMeasurements(orderId, mobile),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Measurements'),
                style: ElevatedButton.styleFrom(backgroundColor: goldColor, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              )
            ],
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        title: Text("Order #${order.orderId.substring(0, 6)}", style: const TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: goldColor),
        actions: [
          IconButton(icon: const Icon(Icons.edit, color: goldColor), onPressed: editOrder),
          IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: deleteOrder),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildSection(
              title: "Customer Details",
              children: [
                buildInfoTile("Name", order.customerName, Icons.person),
                buildInfoTile("Mobile", order.customerMobile, Icons.phone),
                buildInfoTile("Order Date", formatDate(order.orderDate), Icons.calendar_today),
                buildInfoTile("Delivery Date", formatDate(order.deliveryDate), Icons.local_shipping),
              ],
            ),

            buildMeasurementSection(context, order.orderId, order.customerMobile),

            buildSection(
              title: "Items Details",
              children: order.designs.map((d) => buildDesignItem(d)).toList(),
            ),

                        // 3. Payment Info Section [FIXED VARIABLES]
            buildSection(
              title: "Payment Info",
              children: [
                buildPaymentRow("Total Amount", formatMoney(order.subtotal)), // [FIXED]: order.subtotal किया
                buildPaymentRow("Advance Paid", formatMoney(order.advance)),
                const Divider(color: goldColor, thickness: 0.3),
                buildPaymentRow(
                  "Balance Due",
                  formatMoney(order.balance),
                  bold: true,
                ),
              ],
            ),


            // 🟢 WhatsApp Receipt Button (Premium Styled) 📲
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: sendWhatsAppReceipt,
                icon: const Icon(Icons.share_rounded),
                label: const Text("SEND BILL ON WHATSAPP", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            buildSection(
              title: "Order Status",
              children: [
                DropdownButtonFormField<String>(
                  dropdownColor: cardBg,
                  style: const TextStyle(color: Colors.white),
                  value: order.status,
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: goldColor.withOpacity(0.3))),
                    focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: goldColor)),
                  ),
                  items: const [
                    DropdownMenuItem(value: "Pending", child: Text("Pending")),
                    DropdownMenuItem(value: "In Progress", child: Text("In Progress")),
                    DropdownMenuItem(value: "Completed", child: Text("Completed")),
                    DropdownMenuItem(value: "Delivered", child: Text("Delivered")),
                                    ],
                  onChanged: (val) {
                    if (val != null) updateStatus(val);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

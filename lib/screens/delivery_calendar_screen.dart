import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/database_service.dart';
import 'order_detail_screen.dart';

class DeliveryCalendarScreen extends StatefulWidget {
  const DeliveryCalendarScreen({super.key});

  @override
  State<DeliveryCalendarScreen> createState() => _DeliveryCalendarScreenState();
}

class _DeliveryCalendarScreenState extends State<DeliveryCalendarScreen> {
  final List<Map<String, dynamic>> _orders = [];
  static const Color goldColor = Color(0xFFD4AF37);
  static const Color darkBg = Color(0xFF121212);
  static const Color cardBg = Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    final data = DatabaseService.getOrderBox().values
        .whereType<Map>()
        .map((entry) => Map<String, dynamic>.from(entry))
        .toList();

    data.sort((a, b) {
      final dateA = DateTime.tryParse(a['deliveryDate']?.toString() ?? '') ?? DateTime.now();
      final dateB = DateTime.tryParse(b['deliveryDate']?.toString() ?? '') ?? DateTime.now();
      return dateA.compareTo(dateB);
    });

    setState(() {
      _orders
        ..clear()
        ..addAll(data);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        title: const Text('Delivery Calendar', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: goldColor),
      ),
      body: _orders.isEmpty
          ? const Center(
              child: Text('No delivery schedule yet', style: TextStyle(color: Colors.white70)),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: _buildSections(),
            ),
    );
  }

  List<Widget> _buildSections() {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final tomorrowDate = todayDate.add(const Duration(days: 1));

    final sections = <_SectionData>[
      _SectionData('Today', <Map<String, dynamic>>[]),
      _SectionData('Tomorrow', <Map<String, dynamic>>[]),
      _SectionData('Upcoming', <Map<String, dynamic>>[]),
      _SectionData('Overdue', <Map<String, dynamic>>[]),
    ];

    for (final order in _orders) {
      final deliveryDate = DateTime.tryParse(order['deliveryDate']?.toString() ?? '') ?? DateTime.now();
      final deliveryDay = DateTime(deliveryDate.year, deliveryDate.month, deliveryDate.day);
      final status = order['status']?.toString() ?? 'Pending';
      final isOverdue = deliveryDay.isBefore(todayDate) && status != 'Delivered';

      if (isOverdue) {
        sections[3].orders.add(order);
      } else if (deliveryDay == todayDate) {
        sections[0].orders.add(order);
      } else if (deliveryDay == tomorrowDate) {
        sections[1].orders.add(order);
      } else {
        sections[2].orders.add(order);
      }
    }

    return sections.where((section) => section.orders.isNotEmpty).map((section) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(section.title, style: const TextStyle(color: goldColor, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          ...section.orders.map((order) {
            final model = OrderModel.fromMap(order);
            return Card(
              color: cardBg,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(model.customerName.isEmpty ? 'No Name' : model.customerName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text('${_formatDate(model.deliveryDate)} • ${model.mobile} • ${model.status}', style: TextStyle(color: Colors.grey.shade400)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: goldColor),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
                  );
                },
              ),
            );
          }),
        ],
      );
    }).toList();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _SectionData {
  final String title;
  final List<Map<String, dynamic>> orders;

  _SectionData(this.title, this.orders);
}

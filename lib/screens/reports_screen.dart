import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/database_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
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
      final dateA = DateTime.tryParse(a['orderDate']?.toString() ?? '') ?? DateTime.now();
      final dateB = DateTime.tryParse(b['orderDate']?.toString() ?? '') ?? DateTime.now();
      return dateB.compareTo(dateA);
    });

    setState(() {
      _orders
        ..clear()
        ..addAll(data);
    });
  }

  @override
  Widget build(BuildContext context) {
    final models = _orders.map(OrderModel.fromMap).toList();
    final pendingBalance = models.where((order) => order.balance > 0).toList()
      ..sort((a, b) => b.balance.compareTo(a.balance));
    final advanceOrders = models.where((order) => order.advance > 0).toList()
      ..sort((a, b) => b.advance.compareTo(a.advance));

    final totalRevenue = models.fold<double>(0, (sum, order) => sum + order.subtotal);
    final totalPending = models.where((order) => order.balance > 0).length;
    final deliveredCount = models.where((order) => order.status == 'Delivered').length;
    final pendingCount = models.where((order) => order.status == 'Pending').length;

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        title: const Text('Reports', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: goldColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatCard('Orders', models.length.toString()),
          _buildStatCard('Delivered', deliveredCount.toString()),
          _buildStatCard('Pending', pendingCount.toString()),
          _buildStatCard('Revenue', '₹${totalRevenue.toStringAsFixed(0)}'),
          _buildStatCard('Pending Balance', '₹${pendingBalance.fold<double>(0, (sum, order) => sum + order.balance).toStringAsFixed(0)}'),
          _buildStatCard('Advance Received', '₹${advanceOrders.fold<double>(0, (sum, order) => sum + order.advance).toStringAsFixed(0)}'),
          const SizedBox(height: 12),
          _buildSectionTitle('Pending Balance'),
          if (pendingBalance.isEmpty)
            const Text('No pending balances', style: TextStyle(color: Colors.white70))
          else
            ...pendingBalance.map((order) => _buildOrderRow(order.customerName, order.mobile, order.balance)),
          const SizedBox(height: 16),
          _buildSectionTitle('Advance Received'),
          if (advanceOrders.isEmpty)
            const Text('No advances recorded', style: TextStyle(color: Colors.white70))
          else
            ...advanceOrders.map((order) => _buildOrderRow(order.customerName, order.mobile, order.advance)),
          const SizedBox(height: 16),
          _buildSectionTitle('Paid vs Unpaid'),
          _buildInfoTile('Orders with balance 0', '${models.where((order) => order.balance <= 0).length}'),
          _buildInfoTile('Orders with balance due', '$totalPending'),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: goldColor.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(color: goldColor, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(color: goldColor, fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildOrderRow(String name, String mobile, double amount) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name.isEmpty ? 'No Name' : name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(mobile, style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
              ],
            ),
          ),
          Text('₹${amount.toStringAsFixed(0)}', style: const TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

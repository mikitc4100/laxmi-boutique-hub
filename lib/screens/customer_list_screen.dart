import 'package:flutter/material.dart';
import '../services/database_service.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({Key? key}) : super(key: key);

  @override
  _CustomerListScreenState createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = true;

  static const Color goldColor = Color(0xFFD4AF37);
  static const Color darkBg = Color(0xFF121212);
  static const Color cardBg = Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    _loadCustomersData();
  }

  void _loadCustomersData() {
    final orderBox = DatabaseService.getOrderBox();
    final Map<String, Map<String, dynamic>> uniqueCustomers = {};

    // Orders box mein se auto-extracting customer contacts
    for (var order in orderBox.values.whereType<Map>()) {
      final name = order['customerName']?.toString() ?? 'No Name';
      final mobile = order['mobile']?.toString() ?? order['customerMobile']?.toString() ?? '';
      final address = order['address']?.toString() ?? '-';

      if (mobile.isNotEmpty && !uniqueCustomers.containsKey(mobile)) {
        uniqueCustomers[mobile] = {
          'name': name,
          'mobile': mobile,
          'address': address,
        };
      }
    }

    setState(() {
      _customers = uniqueCustomers.values.toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: darkBg, body: Center(child: CircularProgressIndicator(color: goldColor)));
    }

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text('Boutique Customers Directory', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        backgroundColor: cardBg,
        elevation: 0,
      ),
      body: _customers.isEmpty
          ? const Center(child: Text('No premium customers logs registered yet!', style: TextStyle(color: Colors.white70, fontSize: 15)))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _customers.length,
              itemBuilder: (context, index) {
                final customer = _customers[index];

                return Card(
                  color: cardBg,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: goldColor.withOpacity(0.15)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: goldColor.withOpacity(0.1),
                      child: const Icon(Icons.person_pin, color: goldColor),
                    ),
                    title: Text(
                      customer['name'],
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Mobile: ${customer['mobile']}', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text('Locality: ${customer['address']}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                        ],
                      ),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 14, color: goldColor.withOpacity(0.5)),
                  ),
                );
              },
            ),
    );
  }
}

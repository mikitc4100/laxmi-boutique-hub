import 'package:flutter/material.dart';
import '../services/database_service.dart';
import 'order_detail_screen.dart';
import 'customer_screen.dart';

class CustomerDirectoryScreen extends StatefulWidget {
  const CustomerDirectoryScreen({super.key});

  @override
  State<CustomerDirectoryScreen> createState() => _CustomerDirectoryScreenState();
}

class _CustomerDirectoryScreenState extends State<CustomerDirectoryScreen> {
  List<Map<String, dynamic>> allCustomers = [];
  List<Map<String, dynamic>> filteredCustomers = [];
  final searchController = TextEditingController();

  // Royal Black & Gold Luxury Colors 🖤 ⚜️
  static const Color goldColor = Color(0xFFD4AF37);
  static const Color darkBg = Color(0xFF121212);
  static const Color cardBg = Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  void loadCustomers() {
    final data = DatabaseService.getAllUniqueCustomers();
    setState(() {
      allCustomers = data;
      filteredCustomers = data;
    });
  }

  void filterSearch(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        filteredCustomers = allCustomers;
      } else {
        filteredCustomers = allCustomers.where((customer) {
          final name = customer['name'].toString().toLowerCase();
          final mobile = customer['mobile'].toString();
          return name.contains(query.toLowerCase()) || mobile.contains(query);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
  void showCustomerHistory(BuildContext context, Map<String, dynamic> customer) {
    final orders = DatabaseService.getOrdersByCustomer(customer['mobile'].toString());
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: darkBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: goldColor, width: 1),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer['name'].toString(),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: goldColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "📞 ${customer['mobile']} | 📍 ${customer['address'].toString().isEmpty ? 'No Address Specified' : customer['address']}",
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                    ),
                    const Divider(height: 24, color: goldColor),
                    const Text(
                      "Order History",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: orders.isEmpty
                          ? const Center(child: Text("No orders logged for this customer.", style: TextStyle(color: Colors.grey)))
                          : ListView.builder(
                              controller: scrollController,
                              itemCount: orders.length,
                              itemBuilder: (context, index) {
                                final order = orders[index];
                                return Card(
                                  color: cardBg,
                                 shape: RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(10),
  side: BorderSide(color: goldColor.withOpacity(0.2)),
),

                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  child: ListTile(
                                    title: Text("Order ID: #${order['orderId'].toString().substring(0, 6)}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    subtitle: Text("Status: ${order['status']} | Balance: ₹${order['balance']}", style: TextStyle(color: Colors.grey.shade400)),
                                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: goldColor),
                                    onTap: () {
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => OrderDetailScreen(order: order),
                                        ),
                                      ).then((_) => loadCustomers());
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text("Customer Directory", style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        backgroundColor: cardBg,
        iconTheme: const IconThemeData(color: goldColor),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar Widget
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: searchController,
              onChanged: filterSearch,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search customer by name or mobile...",
                hintStyle: TextStyle(color: Colors.grey.shade500),
                prefixIcon: const Icon(Icons.search, color: goldColor),
                filled: true,
                fillColor: cardBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: goldColor.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: goldColor, width: 2),
                ),
              ),
            ),
          ),
          
          // Customer List View
          Expanded(
            child: filteredCustomers.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 48, color: goldColor),
                        SizedBox(height: 8),
                        Text("No customers found", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredCustomers.length,
                    itemBuilder: (context, index) {
                      final customer = filteredCustomers[index];
                      final pendingBalance = double.tryParse(customer['pendingBalance']?.toString() ?? '0') ?? 0.0;

                      return Card(
                        color: cardBg,
                       shape: RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(12),
  side: BorderSide(color: goldColor.withOpacity(0.3)),
),

                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: goldColor.withOpacity(0.1),
                            child: const Icon(Icons.person, color: goldColor),
                          ),
                          title: Text(
                            customer['name'].toString(),
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text("📱 ${customer['mobile']}", style: TextStyle(color: Colors.grey.shade400)),
                              Text("🛍️ Total Orders: ${customer['totalOrders']}", style: TextStyle(color: Colors.grey.shade400)),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text("Due Balance", style: TextStyle(fontSize: 10, color: Colors.grey)),
                              const SizedBox(height: 2),
                              Text(
                                "₹${pendingBalance.toStringAsFixed(0)}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: pendingBalance > 0 ? Colors.redAccent : Colors.greenAccent,
                                ),
                              ),
                            ],
                          ),
                          onTap: () => showCustomerHistory(context, customer),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

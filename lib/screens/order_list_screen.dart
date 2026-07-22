import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/database_service.dart';
import 'new_order_screen.dart';
import 'order_detail_screen.dart';
import 'measurement_screen.dart';
import '../services/receipt_service.dart';

class OrderListScreen extends StatefulWidget {
  final String? status;

  const OrderListScreen({
    super.key,
    this.status,
  });

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final searchController = TextEditingController();
  final List<Map<String, dynamic>> orders = [];
  final List<Map<String, dynamic>> filteredOrders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void loadOrders() {
    final box = DatabaseService.getOrderBox();
    final allOrders = box.values.whereType<Map>().map((order) {
      return Map<String, dynamic>.from(order);
    }).where((order) {
      if (widget.status == null) {
        return true;
      }
      return order["status"]?.toString() == widget.status;
    }).toList();

    allOrders.sort((a, b) {
      final aDate = DateTime.tryParse(a["orderDate"]?.toString() ?? "") ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = DateTime.tryParse(b["orderDate"]?.toString() ?? "") ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    orders
      ..clear()
      ..addAll(allOrders);
    searchOrders(searchController.text);
  }

  void searchOrders(String value) {
    final query = value.toLowerCase().trim();

    setState(() {
      filteredOrders
        ..clear()
        ..addAll(
          orders.where((order) {
            final name = order["customerName"]?.toString().toLowerCase() ?? "";
            final mobile = order["mobile"]?.toString().toLowerCase() ?? "";

            return name.contains(query) || mobile.contains(query);
          }),
        );
    });
  }

  String formatMoney(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? "") ?? 0;
    return "\u20B9 ${amount.toStringAsFixed(0)}";
  }

  String formatDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? "");
    if (date == null) {
      return "-";
    }
    return "${date.day.toString().padLeft(2, "0")}/${date.month.toString().padLeft(2, "0")}/${date.year}";
  }

  Future<void> openNewOrder() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const NewOrderScreen(),
      ),
    );

    if (changed == true) {
      loadOrders();
    }
  }

  Future<void> openDetails(Map<String, dynamic> order) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDetailScreen(order: order),
      ),
    );

    if (changed == true) {
      loadOrders();
    }
  }

  Future<void> duplicateOrder(Map<String, dynamic> order) async {
    final copy = Map<String, dynamic>.from(order);
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    copy['orderId'] = newId;
    copy['orderDate'] = DateTime.now().toIso8601String();
    copy['deliveryDate'] = (DateTime.tryParse(copy['deliveryDate']?.toString() ?? '') ?? DateTime.now()).add(const Duration(days: 7)).toIso8601String();
    copy['status'] = 'Pending';
    copy['balance'] = copy['balance'] ?? copy['subtotal'] ?? 0;
    await DatabaseService.getOrderBox().put(newId, copy);
    loadOrders();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order duplicated')));
  }

  Future<void> deleteOrder(Map<String, dynamic> order) async {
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

    await DatabaseService.getOrderBox().delete(order["orderId"]);
    loadOrders();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Order deleted")),
    );
  }

  Color statusColor(String status) {
    switch (status) {
      case "Ready":
        return Colors.blue;
      case "Delivered":
        return Colors.green;
      default:
        return Colors.orange;
    }
  }
  @override
  Widget build(BuildContext context) {
    final title = widget.status == null ? "Orders" : "${widget.status} Orders";

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.pink,
        actions: [
          IconButton(
            tooltip: "New Order",
            icon: const Icon(Icons.add),
            onPressed: openNewOrder,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text("New Order"),
        onPressed: openNewOrder,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search by customer name or mobile",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: searchOrders,
            ),
          ),
          Expanded(
            child: filteredOrders.isEmpty
                ? const Center(
                    child: Text(
                      "No orders found",
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      final model = OrderModel.fromMap(order);

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => openDetails(order),
                          onLongPress: () => deleteOrder(order),
                          borderRadius: BorderRadius.circular(4),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.pink.shade50,
                                  child: const Icon(
                                    Icons.receipt_long,
                                    color: Colors.pink,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        model.customerName.isEmpty ? "No Name" : model.customerName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text("Mobile: ${model.mobile}"),
                                      Text("Delivery: ${formatDate(model.deliveryDate.toIso8601String())}"),
                                      Text("Balance: ${formatMoney(model.balance)}"),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Chip(
                                            label: Text(model.status),
                                            labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
                                            backgroundColor: statusColor(model.status),
                                            visualDensity: VisualDensity.compact,
                                          ),
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.pink.shade700,
                                              foregroundColor: Colors.white,
                                              visualDensity: VisualDensity.compact,
                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                            ),
                                            icon: const Icon(Icons.straighten, size: 14),
                                            label: const Text("Measurement", style: TextStyle(fontSize: 12)),
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => MeasurementScreen(
                                                    orderId: model.orderId,
                                                    customerMobile: model.mobile,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green.shade700,
                                              foregroundColor: Colors.white,
                                              visualDensity: VisualDensity.compact,
                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                            ),
                                            icon: const Icon(Icons.copy, size: 14),
                                            label: const Text("Duplicate", style: TextStyle(fontSize: 12)),
                                            onPressed: () => duplicateOrder(order),
                                          ),
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue.shade700,
                                              foregroundColor: Colors.white,
                                              visualDensity: VisualDensity.compact,
                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                            ),
                                            icon: const Icon(Icons.receipt_long, size: 14),
                                            label: const Text("Receipt", style: TextStyle(fontSize: 12)),
                                            onPressed: () => ReceiptService.shareReceipt(context, order),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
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

import 'package:flutter/material.dart';

class DashboardRecentOrders extends StatelessWidget {
  final int totalOrders;
  final int pendingOrders;
  final int readyOrders;
  final int completedOrders;

  const DashboardRecentOrders({
    super.key,
    required this.totalOrders,
    required this.pendingOrders,
    required this.readyOrders,
    required this.completedOrders,
  });

  Widget _tile(
    String title,
    int value,
    Color color,
    IconData icon,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(.15),
        child: Icon(
          icon,
          color: color,
        ),
      ),
      title: Text(title),
      trailing: Text(
        value.toString(),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [

            const ListTile(
              title: Text(
                "Today's Summary",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),

            _tile(
              "Total Orders",
              totalOrders,
              Colors.blue,
              Icons.shopping_bag,
            ),

            _tile(
              "Pending",
              pendingOrders,
              Colors.orange,
              Icons.pending_actions,
            ),

            _tile(
              "Ready",
              readyOrders,
              Colors.green,
              Icons.inventory,
            ),

            _tile(
              "Completed",
              completedOrders,
              Colors.purple,
              Icons.check_circle,
            ),
          ],
        ),
      ),
    );
  }
}
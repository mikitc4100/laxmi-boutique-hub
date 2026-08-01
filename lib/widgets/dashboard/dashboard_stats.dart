import 'package:flutter/material.dart';
import '../dashboard_card.dart';

class DashboardStats extends StatelessWidget {
  final int totalOrders;
  final int totalCustomers;
  final int pendingOrders;
  final int readyOrders;
  final int deliveredOrders;
  final int totalDesigns;
  final double totalBalance;

  final VoidCallback? onOrders;
  final VoidCallback? onCustomers;
  final VoidCallback? onPending;
  final VoidCallback? onReady;
  final VoidCallback? onDelivered;
  final VoidCallback? onGallery;

  const DashboardStats({
    super.key,
    required this.totalOrders,
    required this.totalCustomers,
    required this.pendingOrders,
    required this.readyOrders,
    required this.deliveredOrders,
    required this.totalDesigns,
    required this.totalBalance,
    this.onOrders,
    this.onCustomers,
    this.onPending,
    this.onReady,
    this.onDelivered,
    this.onGallery,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: .88,
      children: [

        DashboardCard(
          icon: Icons.photo_library,
          title: "Design Gallery",
          value: "$totalDesigns",
          onTap: onGallery,
        ),

        DashboardCard(
          icon: Icons.people,
          title: "Customers",
          value: "$totalCustomers",
          onTap: onCustomers,
        ),

        DashboardCard(
          icon: Icons.shopping_bag,
          title: "Orders",
          value: "$totalOrders",
          onTap: onOrders,
        ),

        DashboardCard(
          icon: Icons.currency_rupee,
          title: "Balance",
          value: "₹${totalBalance.toStringAsFixed(0)}",
        ),

        DashboardCard(
          icon: Icons.pending_actions,
          title: "Pending",
          value: "$pendingOrders",
          onTap: onPending,
        ),

        DashboardCard(
          icon: Icons.inventory,
          title: "Ready",
          value: "$readyOrders",
          onTap: onReady,
        ),

        DashboardCard(
          icon: Icons.check_circle,
          title: "Completed",
          value: "$deliveredOrders",
          onTap: onDelivered,
        ),
      ],
    );
  }
}
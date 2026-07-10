import 'package:flutter/material.dart';

import '../services/database_service.dart';
import '../widgets/category_card.dart';
import '../widgets/dashboard_card.dart';
import 'design_gallery_screen.dart';
import 'new_order_screen.dart';
import 'order_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int totalOrders = 0;
  int totalCustomers = 0;
  double totalBalance = 0;
  int pendingOrders = 0;
  int readyOrders = 0;
  int deliveredOrders = 0;
  int totalDesigns = 0;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  void loadDashboard() {
    final orders = DatabaseService.getOrderBox().values.whereType<Map>();
    totalDesigns = DatabaseService.getDesignBox().length;
    final mobiles = <String>{};

    totalOrders = 0;
    totalCustomers = 0;
    totalBalance = 0;
    pendingOrders = 0;
    readyOrders = 0;
    deliveredOrders = 0;

    for (final order in orders) {
      totalOrders++;
      mobiles.add(order["mobile"]?.toString() ?? "");

      final status = order["status"]?.toString() ?? "Pending";
      if (status == "Ready") {
        readyOrders++;
      } else if (status == "Delivered") {
        deliveredOrders++;
      } else {
        pendingOrders++;
      }

      totalBalance += double.tryParse(order["balance"]?.toString() ?? "") ?? 0;
    }

    totalCustomers = mobiles.where((mobile) => mobile.isNotEmpty).length;

    setState(() {});
  }

  Future<void> openNewOrder() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const NewOrderScreen(),
      ),
    );

    if (changed == true) {
      loadDashboard();
    }
  }

  Future<void> openOrders({String? status}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderListScreen(status: status),
      ),
    );

    loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.pink,
        centerTitle: true,
        title: const Text(
          "Laxmi Boutique",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text("New Order"),
        onPressed: openNewOrder,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.pink.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.shopping_bag,
                    size: 70,
                    color: Colors.pink,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Welcome to Laxmi Boutique",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text("Boutique Management App"),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.photo_library),
                label: const Text(
                  "DESIGN GALLERY",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DesignGalleryScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Dashboard",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
               DashboardCard(
  icon: Icons.image,
  title: "Designs",
  value: "$totalDesigns",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const DesignGalleryScreen(),
      ),
    ).then((_) {
      loadDashboard();
    });
  },
),
                DashboardCard(
                  icon: Icons.people,
                  title: "Customers",
                  value: "$totalCustomers",
                ),
                DashboardCard(
                  icon: Icons.shopping_cart,
                  title: "Orders",
                  value: "$totalOrders",
                  onTap: () => openOrders(),
                ),
                DashboardCard(
                  icon: Icons.currency_rupee,
                  title: "Balance",
                  value: "\u20B9${totalBalance.toStringAsFixed(0)}",
                ),
                DashboardCard(
                  icon: Icons.pending_actions,
                  title: "Pending",
                  value: "$pendingOrders",
                  onTap: () => openOrders(status: "Pending"),
                ),
                DashboardCard(
                  icon: Icons.inventory,
                  title: "Ready",
                  value: "$readyOrders",
                  onTap: () => openOrders(status: "Ready"),
                ),
                DashboardCard(
                  icon: Icons.check_circle,
                  title: "Delivered",
                  value: "$deliveredOrders",
                  onTap: () => openOrders(status: "Delivered"),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              "Design Categories",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const CategoryCard(icon: Icons.checkroom, title: "Sarees"),
            const CategoryCard(icon: Icons.shopping_bag, title: "Suits"),
            const CategoryCard(icon: Icons.style, title: "Lehengas"),
            const CategoryCard(
              icon: Icons.auto_awesome,
              title: "Neck Designs",
            ),
            const CategoryCard(
              icon: Icons.design_services,
              title: "Collar Designs",
            ),
            const CategoryCard(
              icon: Icons.straighten,
              title: "Pant Designs",
            ),
            const CategoryCard(
              icon: Icons.face_retouching_natural,
              title: "Sleeves",
            ),
            const CategoryCard(
              icon: Icons.collections,
              title: "New Collection",
            ),
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/database_service.dart';
import '../widgets/category_card.dart';
import '../widgets/dashboard_card.dart';
import 'customer_directory_screen.dart'; 
import 'design_gallery_screen.dart';
import 'new_order_screen.dart';
import 'order_list_screen.dart';
import 'delivery_calendar_screen.dart';
import 'reports_screen.dart';
import 'backup_restore_screen.dart';
import 'dart:typed_data';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImageFromGallery() async {
    // pickMultiImage() से एक साथ कई फोटो सेलेक्ट करें
    final List<XFile> images = await _picker.pickMultiImage(
      imageQuality: 85,
    );

    if (images.isNotEmpty) {
      setState(() {
        _selectedImages = images.map((xfile) => File(xfile.path)).toList();
      });

      int savedCount = 0;
      try {
        final designBox = DatabaseService.getDesignBox();
        for (final image in images) {
          final Uint8List imageBytes = await image.readAsBytes();
          final newDesign = {
            "id": DateTime.now().millisecondsSinceEpoch.toString(),
            "image": imageBytes,
            "date": DateTime.now().toIso8601String(),
          };
          await designBox.add(newDesign);
          savedCount++;
        }

        loadDashboard();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("✨ $savedCount डिज़ाइन सफलतापूर्वक डेटाबेस में सेव हो गए!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("❌ सेव करने में दिक्कत आई: $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  int totalOrders = 0;
  int totalCustomers = 0;
  double totalBalance = 0;
  int pendingOrders = 0;
  int readyOrders = 0;
  int deliveredOrders = 0;
  int totalDesigns = 0;

  // Premium Luxury Color Palette 🖤 ⚜️
  static const Color goldColor = Color(0xFFD4AF37); // Metallic Royal Gold
  static const Color darkBg = Color(0xFF121212);    // Premium Deep Black
  static const Color cardBg = Color(0xFF1E1E1E);    // Charcoal Black for Cards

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
      backgroundColor: darkBg, // Full screen deep black
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 2,
        shadowColor: goldColor.withOpacity(0.2),
        centerTitle: true,
        title: const Text(
          "Laxmi Boutique",
          style: TextStyle(fontWeight: FontWeight.bold, color: goldColor, letterSpacing: 1.2),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: goldColor,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add_shopping_cart, fontWeight: FontWeight.bold),
        label: const Text("New Order", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: openNewOrder,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // चुनी हुई इमेजेज़ को ग्रिड में दिखाएं
if (_selectedImages.isNotEmpty)
  Wrap(
    spacing: 8,
    runSpacing: 8,
    children: _selectedImages
        .map(
          (img) => ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(img, height: 100, width: 100, fit: BoxFit.cover),
          ),
        )
        .toList(),
  ),

const SizedBox(height: 10),

// एक साथ कई फोटो चुनने का बटन
ElevatedButton.icon(
  onPressed: _pickImageFromGallery,
  icon: const Icon(Icons.photo_library),
  label: const Text("गैलरी से कई डिज़ाइन चुनें"),
),
            // Welcome Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: goldColor.withOpacity(0.3), width: 1.5),
                boxShadow: [
                  BoxShadow(color: goldColor.withOpacity(0.05), blurRadius: 10, spreadRadius: 2)
                ],
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.shopping_bag,
                    size: 65,
                    color: goldColor,
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Welcome to Laxmi Boutique",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Premium Boutique Suite",
                    style: TextStyle(color: goldColor, fontSize: 13, letterSpacing: 0.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            
            // DESIGN GALLERY BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: goldColor,
                  side: const BorderSide(color: goldColor, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.photo_library),
                label: const Text(
                  "DESIGN GALLERY",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DesignGalleryScreen(),
                    ),
                  ).then((_) => loadDashboard());
                },
              ),
            ),
            const SizedBox(height: 12),
            
                       // CUSTOMER DIRECTORY BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: goldColor,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.contact_phone_rounded),
                label: const Text(
                  "CUSTOMER DIRECTORY",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CustomerDirectoryScreen(),
                    ),
                  ).then((_) => loadDashboard());
                },
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              "Dashboard",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            // Grid Cards Panel
            GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 0.8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                DashboardCard(
                  icon: Icons.image,
                  title: "Total Designs",
                  value: "$totalDesigns",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DesignGalleryScreen(),
                      ),
                    ).then((_) => loadDashboard());
                  },
                ),
                DashboardCard(
                  icon: Icons.people,
                  title: "Customers",
                  value: "$totalCustomers",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CustomerDirectoryScreen(),
                      ),
                    ).then((_) => loadDashboard());
                  },
                ),
                DashboardCard(
                  icon: Icons.shopping_cart,
                  title: "All Orders",
                  value: "$totalOrders",
                  onTap: () => openOrders(),
                ),
                DashboardCard(
                  icon: Icons.currency_rupee,
                  title: "Total Balance",
                  value: "₹${totalBalance.toStringAsFixed(0)}",
                ),
                DashboardCard(
                  icon: Icons.pending_actions,
                  title: "Pending Work",
                  value: "$pendingOrders",
                  onTap: () => openOrders(status: "Pending"),
                ),
                DashboardCard(
                  icon: Icons.inventory,
                  title: "Ready Orders",
                  value: "$readyOrders",
                  onTap: () => openOrders(status: "Ready"),
                ),
                DashboardCard(
                  icon: Icons.check_circle,
                  title: "Delivered",
                  value: "$deliveredOrders",
                  onTap: () => openOrders(status: "Delivered"),
                ),
                DashboardCard(
                  icon: Icons.calendar_today,
                  title: "Deliveries",
                  value: "Calendar",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DeliveryCalendarScreen()),
                    );
                  },
                ),
                DashboardCard(
                  icon: Icons.bar_chart,
                  title: "Reports",
                  value: "Stats",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReportsScreen()),
                    );
                  },
                ),
                DashboardCard(
                  icon: Icons.backup,
                  title: "Backup",
                  value: "Restore",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BackupRestoreScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              "Design Categories",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const CategoryCard(icon: Icons.checkroom, title: "Sarees"),
            const CategoryCard(icon: Icons.shopping_bag, title: "Suits"),
            const CategoryCard(icon: Icons.style, title: "Lehengas"),
            const CategoryCard(icon: Icons.auto_awesome, title: "Neck Designs"),
            const CategoryCard(icon: Icons.design_services, title: "Collar Designs"),
            const CategoryCard(icon: Icons.straighten, title: "Pant Designs"),
            const CategoryCard(icon: Icons.face_retouching_natural, title: "Sleeves"),
            const CategoryCard(icon: Icons.collections, title: "New Collection"),
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }
}

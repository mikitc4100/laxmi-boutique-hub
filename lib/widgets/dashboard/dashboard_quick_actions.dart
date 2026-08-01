import 'package:flutter/material.dart';

class DashboardQuickActions extends StatelessWidget {
  final VoidCallback onNewOrder;
  final VoidCallback onCustomerDirectory;
  final VoidCallback onDesignGallery;

  const DashboardQuickActions({
    super.key,
    required this.onNewOrder,
    required this.onCustomerDirectory,
    required this.onDesignGallery,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: onNewOrder,
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text(
              "NEW ORDER",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: onCustomerDirectory,
            icon: const Icon(Icons.people),
            label: const Text(
              "CUSTOMER DIRECTORY",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: onDesignGallery,
            icon: const Icon(Icons.photo_library),
            label: const Text(
              "DESIGN GALLERY",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
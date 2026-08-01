import 'package:flutter/material.dart';

class DashboardBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DashboardBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.pink,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: "Home",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag),
          label: "Orders",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: "Customers",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.photo_library),
          label: "Gallery",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: "More",
        ),
      ],
    );
  }
}
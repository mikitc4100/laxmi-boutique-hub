import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("⚙️ Settings"),
        centerTitle: true,
        backgroundColor: Colors.pink,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 10),

          const Text(
            "Data Management",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Card(
            elevation: 4,
            child: ListTile(
              leading: const Icon(
                Icons.backup,
                color: Colors.blue,
              ),
              title: const Text("Backup Data"),
              subtitle: const Text(
                "Create a backup of all your data",
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Backup feature coming in next step...",
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          Card(
            elevation: 4,
            child: ListTile(
              leading: const Icon(
                Icons.restore,
                color: Colors.green,
              ),
              title: const Text("Restore Data"),
              subtitle: const Text(
                "Restore data from backup",
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Restore feature coming soon...",
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          const Divider(),

          const SizedBox(height: 10),

          const Text(
            "Laxmi Boutique",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            "Version 1.0.0",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
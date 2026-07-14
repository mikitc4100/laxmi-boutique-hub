import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LocalFolderViewScreen extends StatelessWidget {
  final String folderName; // Jab hum folder par click karenge toh uska naam yahan aayega

  const LocalFolderViewScreen({super.key, required this.folderName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("$folderName Collection"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box('boutique_designs_box').listenable(),
        builder: (context, Box box, _) {
          final allItems = box.values.toList();
          
          // Database mein se sirf is folder ki photos ko filter karke nikalna
          final filteredItems = allItems
              .where((item) => item['folderName'] == folderName)
              .toList();

          if (filteredItems.isEmpty) {
            return const Center(
              child: Text(
                "Is folder mein abhi koi photo nahi hai.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Ek line mein 2 photos dikhane ke liye
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              final item = filteredItems[index];
              final String filePath = item['imagePath'];

              return Card(
                elevation: 3,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Stack(
                  children: [
                    // Phone ki memory se photo uthakar screen par dikhana
                    Positioned.fill(
                      child: Image.file(
                        File(filePath),
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Photo delete karne ka button
                    Positioned(
                      top: 5,
                      right: 5,
                      child: CircleAvatar(
                        backgroundColor: Colors.black45,
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () async {
                            // Database se id hatana aur phone se file delete karna
                            await box.delete(item['id']);
                            if (await File(filePath).exists()) {
                              await File(filePath).delete();
                            }
                          },
                        ),
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

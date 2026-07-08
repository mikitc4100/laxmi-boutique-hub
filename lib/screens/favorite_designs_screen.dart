import 'dart:io';
import 'package:flutter/material.dart';
import '../services/database_service.dart';
import 'full_screen_image.dart';

class FavoriteDesignsScreen extends StatefulWidget {
  const FavoriteDesignsScreen({super.key});

  @override
  State<FavoriteDesignsScreen> createState() =>
      _FavoriteDesignsScreenState();
}

class _FavoriteDesignsScreenState
    extends State<FavoriteDesignsScreen> {
  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  void loadFavorites() {
    final box = DatabaseService.getDesignBox();

    favorites.clear();

    for (var item in box.values) {
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);

        if (map["favorite"] == true) {
          favorites.add(map);
        }
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorite Designs"),
        backgroundColor: Colors.pink,
      ),
      body: favorites.isEmpty
          ? const Center(
              child: Text(
                "No Favorite Designs",
                style: TextStyle(fontSize: 18),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: favorites.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, index) {
                return Card(
                  elevation: 5,
                  child: Column(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FullScreenImage(
                                  imagePath:
                                      favorites[index]["path"].toString(),
                                ),
                              ),
                            );
                          },
                          child: Image.file(
                            File(
                              favorites[index]["path"].toString(),
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Text(
                              favorites[index]["name"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              "₹ ${favorites[index]["price"]}",
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
import 'dart:io';

import 'package:flutter/material.dart';

import '../screens/full_screen_image.dart';

class DesignCard extends StatelessWidget {
  final Map<String, dynamic> design;
  final VoidCallback onEdit;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onShare;

  const DesignCard({
    super.key,
    required this.design,
    required this.onEdit,
    required this.onFavoriteToggle,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final isFavorite = design["favorite"] == true;

    return Card(
      elevation: 5,
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FullScreenImage(
                                imagePath: design["path"].toString(),
                              ),
                            ),
                          );
                        },
                        child: Image.file(
                          File(design["path"].toString()),
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),

                    Positioned(
                      top: 5,
                      left: 5,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blue,
                            size: 20,
                          ),
                          onPressed: onEdit,
                        ),
                      ),
                    ),

                    Positioned(
                      top: 5,
                      right: 5,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: onFavoriteToggle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    Text(
                      design["name"]?.toString() ?? "",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      "₹ ${design["price"]}",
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

          Positioned(
            right: 5,
            bottom: 5,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.share,
                  color: Colors.pink,
                  size: 20,
                ),
                onPressed: onShare,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

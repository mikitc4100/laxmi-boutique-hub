import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({Key? key}) : super(key: key);

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  late Box designBox;
  String selectedCategory = 'All';

  // Categories list aapke requirements ke hisaab se
  final List<String> categories = ['All', 'Shirt', 'Pant', 'Suit', 'Blouse', 'Lehenga', 'Saree'];

  @override
  void initState() {
    super.initState();
    // Hive se designs box ko target karna (dynamic handle kiya hai error se bachne ke liye)
    designBox = Hive.box('designs'); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Design Gallery'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 1. Category Filter List
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    selectedColor: Colors.deepPurple.withOpacity(0.2),
                    checkmarkColor: Colors.deepPurple,
                    onSelected: (bool value) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // 2. Grid View for Designs
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: designBox.listenable(),
              builder: (context, Box box, _) {
                final allDesigns = box.values.toList();
                
                // Category filter logic (safe checking use kiya hai)
                final filteredDesigns = selectedCategory == 'All'
                    ? allDesigns
                    : allDesigns.where((design) {
                        try {
                          return design.category == selectedCategory;
                        } catch (e) {
                          return false;
                        }
                      }).toList();

                if (filteredDesigns.isEmpty) {
                  return const Center(
                    child: Text(
                      'No designs found in this category.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, 
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: filteredDesigns.length,
                  itemBuilder: (context, index) {
                    final design = filteredDesigns[index];

                    // Safely variables read karna bina model import ke
                    String? name;
                    double? price;
                    String? imagePath;
                    bool? isFavorite;

                    try {
                      name = design.name;
                      price = double.tryParse(design.price.toString());
                      imagePath = design.imagePath;
                      isFavorite = design.isFavorite;
                    } catch (e) {
                      // Agar check fail ho toh fallback handles
                    }

                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Design ki Image handles mobile storage path
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                                color: Colors.grey,
                              ),
                              child: imagePath != null && imagePath.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                      child: Image.file(
                                        File(imagePath),
                                        fit: BoxFit.cover, // Yeh error fixed!
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Center(
                                            child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
                                          );
                                        },
                                      ),
                                    )
                                  : const Center(
                                      child: Icon(Icons.image, size: 40, color: Colors.grey),
                                    ),
                            ),
                          ),
                          // Details (Name and Price)
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name ?? 'No Name',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '₹${price ?? 0}',
                                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                                    ),
                                    Icon(
                                      isFavorite == true ? Icons.favorite : Icons.favorite_border,
                                      color: isFavorite == true ? Colors.red : Colors.grey,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

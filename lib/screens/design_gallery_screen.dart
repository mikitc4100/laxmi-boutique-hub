import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/database_service.dart';
import 'design_list_screen.dart';
import 'favorite_designs_screen.dart';

class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() =>
      _DesignGalleryScreenState();
}

class _DesignGalleryScreenState
    extends State<DesignGalleryScreen> {

  final ImagePicker picker = ImagePicker();

  File? selectedImage;

  String selectedCategory = "Sarees";

  List<String> designImages = [];

  final TextEditingController designNameController =
    TextEditingController();

final TextEditingController designPriceController =
    TextEditingController();

  final List<Map<String, dynamic>> categories = const [
    {
      "title": "Sarees",
      "icon": Icons.checkroom,
    },
    {
      "title": "Suits",
      "icon": Icons.shopping_bag,
    },
    {
      "title": "Lehengas",
      "icon": Icons.style,
    },
    {
      "title": "Neck Designs",
      "icon": Icons.auto_awesome,
    },
    {
      "title": "Collar Designs",
      "icon": Icons.design_services,
    },
    {
      "title": "Pant Designs",
      "icon": Icons.straighten,
    },
    {
      "title": "Sleeves",
      "icon": Icons.face_retouching_natural,
    },
    {
      "title": "New Collection",
      "icon": Icons.collections,
    },
  ];

  @override
  void initState() {
    super.initState();
    loadImages();
  }

  void loadImages() {
    final box = DatabaseService.getDesignBox();

    designImages.clear();

    for (dynamic item in box.values) {
      if (item is Map) {
        designImages.add(
          item["path"].toString(),
        );
      }
    }

    setState(() {});
  }

  Future<void> pickImage() async {
    final XFile? image =
        await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image == null) return;

    final box =
        DatabaseService.getDesignBox();

   await box.add({
  "category": selectedCategory,
  "path": image.path,
  "name": designNameController.text,
  "price": designPriceController.text,
  "favorite": false,
});

designNameController.clear();
designPriceController.clear();

    selectedImage = File(image.path);

    loadImages();
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Design Gallery"),
        backgroundColor: Colors.pink,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(
                labelText: "Select Category",
                border: OutlineInputBorder(),
              ),
              items: categories.map((item) {
                return DropdownMenuItem<String>(
                  value: item["title"] as String,
                  child: Text(item["title"] as String),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),
          ),

          Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12),
  child: TextField(
    controller: designNameController,
    decoration: const InputDecoration(
      labelText: "Design Name",
      border: OutlineInputBorder(),
    ),
  ),
),

const SizedBox(height: 10),

Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12),
  child: TextField(
    controller: designPriceController,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "Price",
      border: OutlineInputBorder(),
      prefixText: "₹ ",
    ),
  ),
),

const SizedBox(height: 10),

ElevatedButton.icon(
  icon: const Icon(Icons.favorite, color: Colors.red),
  label: const Text("Favorite Designs"),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>  FavoriteDesignsScreen(),
      ),
    );
  },
),

          ElevatedButton.icon(
            onPressed: pickImage,
            icon: const Icon(Icons.upload),
            label: const Text("Upload Design"),
          ),

          const SizedBox(height: 10),

          if (designImages.isNotEmpty)
            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: designImages.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.file(
                      File(designImages[index]),
                      width: 150,
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: categories.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                                return Card(
                  elevation: 5,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DesignListScreen(
                            category: categories[index]["title"] as String,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          categories[index]["icon"] as IconData,
                          size: 55,
                          color: Colors.pink,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          categories[index]["title"] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
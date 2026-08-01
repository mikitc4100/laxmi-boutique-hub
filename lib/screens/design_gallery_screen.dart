import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/database_service.dart';
import '../utils/design_number_generator.dart';

class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() =>
      _DesignGalleryScreenState();
}

class _DesignGalleryScreenState
    extends State<DesignGalleryScreen> {
  late Box designBox;

  final ImagePicker picker = ImagePicker();

  bool isLoading = true;

  String? selectedFolder;

  final TextEditingController searchController =
      TextEditingController();

  String searchText = "";

  static const Color goldColor = Color(0xffD4AF37);
  static const Color darkBg = Color(0xff121212);
  static const Color cardBg = Color(0xff1E1E1E);

  final List<String> categories = [
    "Sarees",
    "Suits",
    "Lehengas",
    "Neck Designs",
    "Collar Designs",
    "Pant Designs",
    "Sleeves",
    "New Collection",
  ];

  @override
  void initState() {
    super.initState();
    loadBox();
  }

  Future<void> loadBox() async {
    designBox = DatabaseService.getDesignBox();

    setState(() {
      isLoading = false;
    });
  }

  Future<void> saveDesign({
    required XFile image,
    required String category,
    required String designNumber,
    required String price,
  }) async {
    final id =
        DateTime.now().millisecondsSinceEpoch.toString();

    final appDir =
        await getApplicationDocumentsDirectory();

    final String fileExtension =
        p.extension(image.path);

    final String uniqueFileName =
        "${DateTime.now().millisecondsSinceEpoch}$fileExtension";

    final String savedPath =
        p.join(appDir.path, uniqueFileName);

    await File(image.path).copy(savedPath);

    print("COPY DONE");
    print(savedPath);

    await designBox.put(id, {
      "id": id,
      "category": category,
      "name": designNumber,
      "designNumber": designNumber,
      "price": price,
      "path": savedPath,
      "favorite": false,
    });

    print("Saved successfully");
    print(designBox.length);
  }

  // 📥 Single Upload Dialog
  Future<void> showUploadDialog() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    String selectedCategory =
        selectedFolder ?? categories.first;

    List<XFile> selectedImages = [];

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardBg,
              title: const Text(
                "Upload Designs",
                style: TextStyle(
                  color: goldColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      dropdownColor: cardBg,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      decoration: const InputDecoration(
                        labelText: "Category",
                        labelStyle: TextStyle(
                          color: goldColor,
                        ),
                      ),
                      items: categories.map((e) {
                        return DropdownMenuItem(
                          value: e,
                          child: Text(
                            e,
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),

                                        const SizedBox(height: 15),

                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: goldColor,
                        foregroundColor: Colors.black,
                      ),
                      icon: const Icon(Icons.photo_library),
                      label: const Text("Select Multiple Photos"),
                      onPressed: () async {
                        final List<XFile>? images =
                            await picker.pickMultiImage(
                          imageQuality: 85,
                        );

                        if (images == null || images.isEmpty) return;

                        setDialogState(() {
                          selectedImages = images;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "${selectedImages.length} photos selected",
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: nameController,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      decoration: const InputDecoration(
                        labelText: "Design Name Prefix",
                        labelStyle: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      decoration: const InputDecoration(
                        labelText: "Price",
                        labelStyle: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Cancel",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: goldColor,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () async {
                    print("Upload button pressed");
                    print(
                      "Selected Images: ${selectedImages.length}",
                    );

                    if (selectedImages.isEmpty) return;

                    for (final image in selectedImages) {
                      final designNumber =
                          await DesignNumberGenerator.generate(
                        selectedCategory,
                      );

                      print("Saving: ${image.path}");

                      await saveDesign(
                        image: image,
                        category: selectedCategory,
                        designNumber: designNumber,
                        price: priceController.text,
                      );
                    }

                    if (mounted) {
                      setState(() {});
                    }

                    Navigator.pop(context);
                  },
                  child: const Text("Upload"),
                ),
              ],
            );
          },
        );
      },
    );
  }

    @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: darkBg,
        body: Center(
          child: CircularProgressIndicator(
            color: goldColor,
          ),
        ),
      );
    }

    // SCENARIO 1: Main Dashboard Screen (8 Folders)
    if (selectedFolder == null) {
      return Scaffold(
        backgroundColor: darkBg,
        appBar: AppBar(
          backgroundColor: cardBg,
          elevation: 0,
          title: const Text(
            "Premium Design Gallery",
            style: TextStyle(
              color: goldColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: goldColor,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text("📷 Gallery se Kai Design Chune"),
                  onPressed: showUploadDialog,
                ),
              ),
            ),
            // Grid of folders
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: categories.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedFolder = categories[index];
                      });
                    },
                    child: Card(
                      color: cardBg,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.folder,
                            size: 55,
                            color: goldColor,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            categories[index],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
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

    // SCENARIO 2: Folder ke andar ki screen

    final allDesigns = designBox.values.toList();

    final filteredDesigns = allDesigns.where((item) {
      // Match the selected category first.
      if (item["category"] != selectedFolder) {
        return false;
      }

      // If no search text, include all designs for this category.
      if (searchText.isEmpty) {
        return true;
      }

      // Support searching by both designNumber (new designs) and name (legacy field).
      final designNum = (item["designNumber"] ?? item["name"] ?? "").toString().toLowerCase();
      return designNum.contains(searchText.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: goldColor,
          ),
          onPressed: () {
            setState(() {
              selectedFolder = null;
              searchText = "";
              searchController.clear();
            });
          },
        ),
        title: Text(
          "$selectedFolder Gallery",
          style: const TextStyle(
            color: goldColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: goldColor,
                  foregroundColor: Colors.black,
                ),
                icon: const Icon(Icons.photo_camera),
                label: const Text("📷 Gallery se Kai Design Chune"),
                onPressed: showUploadDialog,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              style: const TextStyle(
                color: Colors.white,
              ),
              decoration: InputDecoration(
                hintText: "Search Design Number",
                hintStyle: const TextStyle(
                  color: Colors.white54,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: goldColor,
                ),
                filled: true,
                fillColor: cardBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),

                    Expanded(
            child: filteredDesigns.isEmpty
                ? const Center(
                    child: Text(
                      "No Designs Found",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredDesigns.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.75,
                    ),
                    itemBuilder: (context, index) {
                      final design = Map<String, dynamic>.from(
                        filteredDesigns[index],
                      );

                      final imageFile = File(
                        design["path"] ?? "",
                      );

                      return Card(
                        color: cardBg,
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Column(
                              children: [
                                Expanded(
                                  child: imageFile.existsSync()
                                      ? Image.file(
                                          imageFile,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                        )
                                      : const Icon(
                                          Icons.image,
                                          color: Colors.white,
                                        ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    children: [
                                      Text(
                                        design["designNumber"] ?? "",
                                        style: const TextStyle(
                                          color: goldColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "₹ ${design["price"] ?? "0"}",
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Positioned(
                              top: 5,
                              right: 5,
                              child: CircleAvatar(
                                backgroundColor: Colors.black54,
                                radius: 16,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.redAccent,
                                    size: 16,
                                  ),
                                  onPressed: () async {
                                    await designBox.delete(
                                      design["id"],
                                    );

                                    setState(() {});
                                  },
                                ),
                              ),
                            ),
                          ],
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

                                            
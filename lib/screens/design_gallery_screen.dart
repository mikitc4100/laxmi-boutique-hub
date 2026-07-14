import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart'; // Sahi import check karein
import '../services/database_service.dart';

class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  late Box designBox;
  final ImagePicker picker = ImagePicker();
  bool isLoading = true;
  
  // Is variable se track hoga ki user abhi kis folder ke andar hai
  String? selectedFolder;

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
    required String name,
    required String price,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await designBox.put(id, {
      "id": id,
      "category": category,
      "name": name,
      "price": price,
      "path": image.path,
      "favorite": false,
    });
  }

  // 📥 Yeh Single Sahi Dialog hai jo har jagah se Multiple Photos hi kholega
  Future<void> showUploadDialog() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    String selectedCategory = selectedFolder ?? categories.first;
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
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Category",
                        labelStyle: TextStyle(color: goldColor),
                      ),
                      items: categories.map((e) {
                        return DropdownMenuItem(
                          value: e,
                          child: Text(e, style: const TextStyle(color: Colors.white)),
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
                    // Yahan par humne file_picker ka dynamic multiple selection code set kar diya hai
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: goldColor,
                        foregroundColor: Colors.black,
                      ),
                      icon: const Icon(Icons.photo_library),
                      label: const Text("Select Multiple Photos"),
                      onPressed: () async {
                        FilePickerResult? result = await FilePicker.platform.pickFiles(
                          allowMultiple: true, // Ek sath kai photos chunne ke liye
                          type: FileType.image, // Sirf photos dikhane ke liye
                        );

                        if (result != null && result.files.isNotEmpty) {
                          setDialogState(() {
                            selectedImages = result.files
                                .where((file) => file.path != null)
                                .map((file) => XFile(file.path!))
                                .toList();
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "${selectedImages.length} photos selected",
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Design Name Prefix",
                        labelStyle: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Price",
                        labelStyle: TextStyle(color: Colors.white70),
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
                  child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: goldColor,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () async {
                    if (selectedImages.isEmpty) return;
                    for (int i = 0; i < selectedImages.length; i++) {
                      await saveDesign(
                        image: selectedImages[i],
                        category: selectedCategory,
                        name: "${nameController.text} ${i + 1}",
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
        body: GridView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.folder, size: 55, color: goldColor),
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
        floatingActionButton: FloatingActionButton(
          backgroundColor: goldColor,
          foregroundColor: Colors.black,
          onPressed: showUploadDialog, // Dashboard wala button ab bilkul naya dialog kholega
          child: const Icon(Icons.add),
        ),
      );
    }

    // SCENARIO 2: Folder ke andar ki screen
    final allDesigns = designBox.values.toList();
    final filteredDesigns = allDesigns
        .where((item) => item['category'] == selectedFolder)
        .toList();
            return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        // Back arrow button jisse aap wapas 8 folders wale page par ja sakein
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: goldColor),
          onPressed: () {
            setState(() {
              selectedFolder = null; // Wapas folders list par jaane ke liye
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
      body: filteredDesigns.isEmpty
          ? const Center(
              child: Text(
                "No Designs Uploaded",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filteredDesigns.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: .75,
              ),
              itemBuilder: (context, index) {
                final design = Map<String, dynamic>.from(filteredDesigns[index]);
                final imageFile = File(design["path"] ?? "");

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
                            key: Key(design['id'].toString()),
                            child: Column(
                              children: [
                                Text(
                                  design["name"] ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  design["category"] ?? "",
                                  style: const TextStyle(
                                    color: goldColor,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "₹ ${design["price"] ?? "0"}",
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
                      // Photo delete karne ke liye right side par ek chota button
                      Positioned(
                        top: 5,
                        right: 5,
                        child: CircleAvatar(
                          backgroundColor: Colors.black54,
                          radius: 16,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.delete, color: Colors.redAccent, size: 16),
                            onPressed: () async {
                              await designBox.delete(design['id']);
                              setState(() {}); // Screen refresh karne ke liye
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      // Folder ke andar se bhi direct photos add karne ka button
      floatingActionButton: FloatingActionButton(
        backgroundColor: goldColor,
        foregroundColor: Colors.black,
        onPressed: showUploadDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

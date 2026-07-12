import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../services/database_service.dart';

class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({Key? key}) : super(key: key);

  @override
  _DesignGalleryScreenState createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  late Box _designBox;
  bool _isLoading = true;
  final ImagePicker _picker = ImagePicker();

  static const Color goldColor = Color(0xFFD4AF37);
  static const Color darkBg = Color(0xFF121212);
  static const Color cardBg = Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    _designBox = DatabaseService.getDesignBox();
    setState(() => _isLoading = false);
  }

  Future<void> _addDesign(XFile image, String name, String price) async {
    final id = 'DSN${DateTime.now().millisecondsSinceEpoch}';
    final newDesign = {
      'id': id,
      'name': name,
      'path': image.path,
      'price': double.tryParse(price) ?? 0.0,
    };
    await _designBox.put(id, newDesign);
    setState(() {});
  }

  void _showAddDesignDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    XFile? selectedImage;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cardBg,
          title: const Text('Upload New Design', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final img = await _picker.pickImage(source: ImageSource.gallery);
                    if (img != null) {
                      setDialogState(() => selectedImage = img);
                    }
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: darkBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: goldColor.withOpacity(0.3)),
                    ),
                    child: selectedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(File(selectedImage!.path), fit: BoxFit.cover),
                          )
                        : const Icon(Icons.add_a_photo, color: goldColor, size: 40),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Design Name', labelStyle: TextStyle(color: Colors.grey)),
                ),
                TextField(
                  controller: priceController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Standard Stitching Rate (₹)', labelStyle: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: goldColor, foregroundColor: Colors.black),
              onPressed: () {
                if (nameController.text.isEmpty || selectedImage == null) return;
                _addDesign(selectedImage!, nameController.text, priceController.text);
                Navigator.pop(context);
              },
              child: const Text('Save Design'),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: darkBg, body: Center(child: CircularProgressIndicator(color: goldColor)));
    }

    final designs = _designBox.values.toList();

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text('Premium Design Gallery', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        backgroundColor: cardBg,
        iconTheme: const IconThemeData(color: goldColor),
        elevation: 0,
      ),
      body: designs.isEmpty
          ? const Center(child: Text('No designs uploaded yet!', style: TextStyle(color: Colors.white70, fontSize: 16)))
          : GridView.builder(
              padding: const EdgeInsets.all(14),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: designs.length,
              itemBuilder: (context, index) {
                final design = Map<String, dynamic>.from(designs[index]);
                final file = File(design['path'] ?? '');

                return Card(
                  color: cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: goldColor.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: darkBg,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          ),
                          child: file.existsSync()
                              ? ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                  child: Image.file(file, fit: BoxFit.cover),
                                )
                              : const Icon(Icons.image, color: Colors.grey, size: 40),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              design['name'] ?? 'Custom Design',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '₹ ${design['price'] ?? 0}',
                              style: const TextStyle(color: goldColor, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: goldColor,
        foregroundColor: Colors.black,
        onPressed: _showAddDesignDialog,
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}

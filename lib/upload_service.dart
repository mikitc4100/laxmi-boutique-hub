import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class LocalDesignStorageService {
  final ImagePicker _picker = ImagePicker();
  final _uuid = const Uuid();

  // Aapke saare folders ki list
  final List<String> boutiqueFolders = [
    'Sarees',
    'Suits',
    'Lehengas',
    'Neck Designs',
    'Collar Designs',
    'Pant Designs',
    'Sleeves',
    'New Collection'
  ];

  // Gallery se ek sath kai photos select karne ke liye function
  Future<void> pickMultipleImages(BuildContext context) async {
    final List<XFile> selectedFiles = await _picker.pickMultiImage();

    if (selectedFiles.isNotEmpty) {
      _showFolderSelectionSheet(context, selectedFiles);
    }
  }

  // Camera se photo click karne ke liye function
  Future<void> pickFromCamera(BuildContext context) async {
    final XFile? cameraFile = await _picker.pickImage(source: ImageSource.camera);

    if (cameraFile != null) {
      _showFolderSelectionSheet(context, [cameraFile]);
    }
  }

  // Folder select karne wala Pop-up screen
  void _showFolderSelectionSheet(BuildContext context, List<XFile> images) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15))
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Kis folder mai save karna hai? (${images.length} photos)",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: boutiqueFolders.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const Icon(Icons.folder, color: Colors.indigo),
                      title: Text(boutiqueFolders[index]),
                      onTap: () {
                        Navigator.pop(context); // Pop-up band karein
                        _saveImagesLocally(context, images, boutiqueFolders[index]); // Save karein
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Photos ko phone ki memory mai permanent save karne ka logic
  Future<void> _saveImagesLocally(BuildContext context, List<XFile> images, String folderName) async {
    // Screen par loader dikhane ke liye
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final box = Hive.box('boutique_designs_box');

      for (var xFile in images) {
        final File extensionFile = File(xFile.path);
        final String fileExtension = p.extension(extensionFile.path);
        
        // Har photo ke liye ek unique id aur name banana
        final String uniqueFileName = "${_uuid.v4()}$fileExtension";
        final String savedPath = p.join(appDir.path, uniqueFileName);

        // Photo ko copy karke permanent storage mein daalna
        await File(xFile.path).copy(savedPath);

        // Hive database mein folder name ke sath entry save karna
        final String recordId = _uuid.v4();
        await box.put(recordId, {
          'id': recordId,
          'imagePath': savedPath, 
          'folderName': folderName, // Jaise 'Sarees' ya 'Suits'
          'timestamp': DateTime.now().toIso8601String(),
        });
      }

      Navigator.pop(context); // Loader band karein
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Photos successfully $folderName folder mein save ho gayi hain!")),
      );
    } catch (e) {
      Navigator.pop(context); // Loader band karein
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Save karne mein dikkat aayi: $e")),
      );
    }
  }
}

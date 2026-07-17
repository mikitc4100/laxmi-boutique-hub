import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:laxmi_boutique/services/firebase_service.dart';

class FirebaseStorageService {
  static Future<String?> uploadDesignImage({
    required String fileName,
    required Uint8List bytes,
    String folder = 'designs/images',
  }) async {
    final isReady = await FirebaseService.initialize();
    if (!isReady) {
      return null;
    }

    final ref = FirebaseStorage.instance.ref().child('$folder/$fileName');
    final task = await ref.putData(bytes);
    return task.ref.getDownloadURL();
  }
}

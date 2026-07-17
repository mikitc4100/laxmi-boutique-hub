import 'package:firebase_core/firebase_core.dart';
import 'package:laxmi_boutique/firebase_options.dart';

class FirebaseService {
  static bool _initialized = false;

  static Future<bool> initialize() async {
    if (_initialized) {
      return true;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _initialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isReady() async {
    return initialize();
  }
}

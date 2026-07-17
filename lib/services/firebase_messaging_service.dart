import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:laxmi_boutique/services/firebase_service.dart';

class FirebaseMessagingService {
  static Future<void> initialize() async {
    final isReady = await FirebaseService.initialize();
    if (!isReady) {
      return;
    }

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    await messaging.getToken();
  }
}

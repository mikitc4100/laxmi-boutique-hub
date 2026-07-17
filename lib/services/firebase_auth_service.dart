import 'package:firebase_auth/firebase_auth.dart';
import 'package:laxmi_boutique/services/firebase_service.dart';

class FirebaseAuthService {
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static Future<void> initialize() async {
    await FirebaseService.initialize();
  }

  static Future<void> requestOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
  }) async {
    await initialize();
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (_) {},
      verificationFailed: (_) {},
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  static Future<UserCredential?> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    await initialize();
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _auth.signInWithCredential(credential);
  }
}

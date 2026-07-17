import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laxmi_boutique/services/firebase_service.dart';

class FirebaseFirestoreService {
  static FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  static Future<void> initialize() async {
    await FirebaseService.initialize();
  }

  static Future<void> setDocument({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    await initialize();
    await _firestore.collection(collection).doc(id).set(data, SetOptions(merge: true));
  }

  static Future<void> deleteDocument({
    required String collection,
    required String id,
  }) async {
    await initialize();
    await _firestore.collection(collection).doc(id).delete();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> streamCollection(String collection) {
    return _firestore.collection(collection).snapshots();
  }

  static Future<List<Map<String, dynamic>>> getCollection(String collection) async {
    await initialize();
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  static Future<List<Map<String, dynamic>>> getCollectionByField({
    required String collection,
    required String field,
    required String value,
  }) async {
    await initialize();
    final snapshot = await _firestore.collection(collection).where(field, isEqualTo: value).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }
}

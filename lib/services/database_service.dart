import 'package:hive_flutter/hive_flutter.dart';

class DatabaseService {
  static const String orderBox = "orders";
  static const String customerBox = "customers";
  static const String measurementBox = "measurements";
  static const String paymentBox = "payments";
  static const String designBox = "designs";

  static Future<void> init() async {
    await Hive.initFlutter();

    await Hive.openBox(orderBox);
    await Hive.openBox(customerBox);
    await Hive.openBox(measurementBox);
    await Hive.openBox(paymentBox);
    await Hive.openBox(designBox);
  }

  // ===========================
  // BOXES
  // ===========================

  static Box getOrderBox() {
    return Hive.box(orderBox);
  }

  static Box getCustomerBox() {
    return Hive.box(customerBox);
  }

  static Box getMeasurementBox() {
    return Hive.box(measurementBox);
  }

  static Box getPaymentBox() {
    return Hive.box(paymentBox);
  }

  static Box getDesignBox() {
    return Hive.box(designBox);
  }

  // ===========================
  // CUSTOMER FUNCTIONS
  // ===========================

  static Future<void> saveCustomer({
    required String name,
    required String mobile,
    required String address,
  }) async {
    final box = getCustomerBox();

    await box.put(mobile, {
      "name": name,
      "mobile": mobile,
      "address": address,
      "createdAt": DateTime.now().toIso8601String(),
    });
  }

  static Map<String, dynamic>? getCustomerByMobile(String mobile) {
    final box = getCustomerBox();

    final data = box.get(mobile);

    if (data == null) {
      return null;
    }

    return Map<String, dynamic>.from(data);
  }

  static List<Map<String, dynamic>> getAllCustomers() {
    final box = getCustomerBox();

    return box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static bool customerExists(String mobile) {
    final box = getCustomerBox();
    return box.containsKey(mobile);
  }

  static Future<void> deleteCustomer(String mobile) async {
    final box = getCustomerBox();
    await box.delete(mobile);
  }

  // ===========================
  // ORDER FUNCTIONS
  // ===========================

  static Future<void> saveOrder(
      String id,
      Map<String, dynamic> order,
      ) async {
    await getOrderBox().put(id, order);
  }

  static Future<void> deleteOrder(String id) async {
    await getOrderBox().delete(id);
  }

  // ===========================
  // DESIGN FUNCTIONS
  // ===========================

  static Future<void> saveDesign(
      String id,
      Map<String, dynamic> design,
      ) async {
    await getDesignBox().put(id, design);
  }

  static Future<void> deleteDesign(String id) async {
    await getDesignBox().delete(id);
  }
 
}
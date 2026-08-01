import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseService {
  static const String orderBox = "orders";
  static const String customerBox = "customers";
  static const String measurementBox = "measurements";
  static const String paymentBox = "payments";
  static const String designBox = "designs";
  static const String settingsBox = "settings";

  static Future<void> init() async {
    await Hive.initFlutter();

    await Hive.openBox(orderBox);
    await Hive.openBox(customerBox);
    await Hive.openBox(measurementBox);
    await Hive.openBox(paymentBox);
    await Hive.openBox(designBox);
    await Hive.openBox(settingsBox);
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

  static Box getSettingsBox() {
  return Hive.box(settingsBox);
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

  static Future<String> backupDataToFile() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/laxmi_boutique_backup.json');
    final payload = {
      'orders': _serializeBox(getOrderBox()),
      'customers': _serializeBox(getCustomerBox()),
      'measurements': _serializeBox(getMeasurementBox()),
      'payments': _serializeBox(getPaymentBox()),
      'designs': _serializeBox(getDesignBox()),
    };

    await file.writeAsString(jsonEncode(payload));
    return file.path;
  }

  static Future<void> restoreDataFromFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw Exception('Backup file not found');
    }

    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid backup format');
    }

    await _restoreBox(getOrderBox(), decoded['orders']);
    await _restoreBox(getCustomerBox(), decoded['customers']);
    await _restoreBox(getMeasurementBox(), decoded['measurements']);
    await _restoreBox(getPaymentBox(), decoded['payments']);
    await _restoreBox(getDesignBox(), decoded['designs']);
  }

  static Map<String, dynamic> _serializeBox(Box box) {
    final result = <String, dynamic>{};
    for (final entry in box.toMap().entries) {
      result[entry.key.toString()] = _serializeValue(entry.value);
    }
    return result;
  }

  static dynamic _serializeValue(dynamic value) {
    if (value is Uint8List) {
      return base64Encode(value);
    }
    if (value is Map) {
      final output = <String, dynamic>{};
      value.forEach((key, item) {
        output[key.toString()] = _serializeValue(item);
      });
      return output;
    }
    if (value is List) {
      return value.map(_serializeValue).toList();
    }
    if (value is DateTime) {
      return value.toIso8601String();
    }
    return value;
  }

  static Future<void> _restoreBox(Box box, dynamic payload) async {
    await box.clear();
    if (payload is Map) {
      for (final entry in payload.entries) {
        await box.put(entry.key, _restoreValue(entry.value));
      }
    }
  }

  static dynamic _restoreValue(dynamic value) {
    if (value is String && _looksLikeBase64(value)) {
      try {
        return base64Decode(value);
      } catch (_) {
        return value;
      }
    }
    if (value is Map) {
      final output = <String, dynamic>{};
      value.forEach((key, item) {
        output[key.toString()] = _restoreValue(item);
      });
      return output;
    }
    if (value is List) {
      return value.map(_restoreValue).toList();
    }
    return value;
  }

  static bool _looksLikeBase64(String value) {
    if (value.length % 4 != 0) {
      return false;
    }
    final regex = RegExp(r'^[A-Za-z0-9+/=]+$');
    return regex.hasMatch(value);
  }
    // 1. सभी ग्राहकों (Unique Customers) की लिस्ट और उनकी समरी निकालना
  static List<Map<String, dynamic>> getAllUniqueCustomers() {
    final orderBox = getOrderBox();
    final Map<String, Map<String, dynamic>> customerMap = {};

    for (var rawOrder in orderBox.values) {
      if (rawOrder is Map) {
        final mobile = rawOrder['mobile']?.toString().trim() ?? '';
        final name = rawOrder['customerName']?.toString() ?? '';
        final address = rawOrder['address']?.toString() ?? '';
        final balance = double.tryParse(rawOrder['balanceDue']?.toString() ?? '0') ?? 0.0;

        if (mobile.isNotEmpty) {
          if (!customerMap.containsKey(mobile)) {
            customerMap[mobile] = {
              'name': name,
              'mobile': mobile,
              'address': address,
              'totalOrders': 1,
              'pendingBalance': balance,
            };
          } else {
            customerMap[mobile]!['totalOrders'] = (customerMap[mobile]!['totalOrders'] as int) + 1;
            customerMap[mobile]!['pendingBalance'] = (customerMap[mobile]!['pendingBalance'] as double) + balance;
          }
        }
      }
    }
    return customerMap.values.toList();
  }

  // 2. किसी एक विशिष्ट कस्टमर की पूरी ऑर्डर हिस्ट्री (All Orders) निकालना
  static List<Map<String, dynamic>> getOrdersByCustomer(String customerMobile) {
    final orderBox = getOrderBox();
    final List<Map<String, dynamic>> customerOrders = [];

    for (var rawOrder in orderBox.values) {
      if (rawOrder is Map) {
        final mobile = rawOrder['mobile']?.toString().trim() ?? '';
        if (mobile == customerMobile.trim()) {
          customerOrders.add(Map<String, dynamic>.from(rawOrder));
        }
      }
    }
    
    // नए ऑर्डर्स को सबसे ऊपर दिखाने के लिए सॉर्ट करना
    customerOrders.sort((a, b) {
      final dateA = DateTime.tryParse(a['orderDate']?.toString() ?? '') ?? DateTime.now();
      final dateB = DateTime.tryParse(b['orderDate']?.toString() ?? '') ?? DateTime.now();
      return dateB.compareTo(dateA);
    });

    return customerOrders;
  }

 
}
import 'package:hive_flutter/hive_flutter.dart';
import 'package:laxmi_boutique/services/repositories/app_repository.dart';

class HiveRepository implements AppRepository {
  static const String orderBox = 'orders';
  static const String customerBox = 'customers';
  static const String measurementBox = 'measurements';
  static const String paymentBox = 'payments';
  static const String designBox = 'designs';

  @override
  Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox(orderBox);
    await Hive.openBox(customerBox);
    await Hive.openBox(measurementBox);
    await Hive.openBox(paymentBox);
    await Hive.openBox(designBox);
  }

  Box get _orderBox => Hive.box(orderBox);
  Box get _customerBox => Hive.box(customerBox);
  Box get _designBox => Hive.box(designBox);

  @override
  Future<void> saveCustomer({
    required String name,
    required String mobile,
    required String address,
  }) async {
    await _customerBox.put(mobile, {
      'name': name,
      'mobile': mobile,
      'address': address,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> saveOrder(String id, Map<String, dynamic> order) async {
    await _orderBox.put(id, order);
  }

  @override
  Future<void> saveDesign(String id, Map<String, dynamic> design) async {
    await _designBox.put(id, design);
  }

  @override
  List<Map<String, dynamic>> getAllCustomers() {
    return _customerBox.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  List<Map<String, dynamic>> getOrdersByCustomer(String customerMobile) {
    final customerOrders = <Map<String, dynamic>>[];
    for (final rawOrder in _orderBox.values) {
      if (rawOrder is Map) {
        final mobile = rawOrder['mobile']?.toString().trim() ?? '';
        if (mobile == customerMobile.trim()) {
          customerOrders.add(Map<String, dynamic>.from(rawOrder));
        }
      }
    }

    customerOrders.sort((a, b) {
      final dateA = DateTime.tryParse(a['orderDate']?.toString() ?? '') ?? DateTime.now();
      final dateB = DateTime.tryParse(b['orderDate']?.toString() ?? '') ?? DateTime.now();
      return dateB.compareTo(dateA);
    });

    return customerOrders;
  }
}

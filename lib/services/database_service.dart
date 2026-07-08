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
}
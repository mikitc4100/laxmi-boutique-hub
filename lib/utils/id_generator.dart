import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class IdGenerator {
  static final Uuid _uuid = const Uuid();

  static String generateCustomerId() {
    return "CUS-${_uuid.v4().substring(0, 8).toUpperCase()}";
  }

  static String generateOrderId() {
    final year = DateFormat("yyyy").format(DateTime.now());
    final random = _uuid.v4().substring(0, 6).toUpperCase();

    return "LB-$year-$random";
  }
}
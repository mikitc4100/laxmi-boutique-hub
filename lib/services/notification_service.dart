import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  /// Initialize notification service
  Future<void> init() async {
    debugPrint("Notification Service Initialized");
  }

  // 1. सुंदर व्हाट्सएप मैसेज का टेक्स्ट तैयार करना 💰
  String _buildOrderMessage(Map<String, dynamic> order) {
    final name = order['customerName'] ?? 'Customer';
    final orderId = order['orderId']?.toString().substring(0, 6) ?? '';
    final total = order['totalAmount']?.toString() ?? '0';
    final advance = order['advancePaid']?.toString() ?? order['advance']?.toString() ?? '0';
    final balance = order['balanceDue']?.toString() ?? '0';
    final status = order['status'] ?? 'Pending';

    // व्हाट्सएप के लिए बोल्ड (*) और नए पैराग्राफ (\n) के साथ बिल रसीद
    return Uri.encodeComponent(
      "🙏 *Laxmi Boutique - Order Receipt* 🙏\n\n"
      "Hello *${name}*,\n"
      "Your order has been successfully logged! Here are the details:\n\n"
      "🆔 *Order ID:* #${orderId}\n"
      "⚙️ *Status:* ${status}\n"
      "💰 *Total Amount:* ₹${total}\n"
      "💵 *Advance Paid:* ₹${advance}\n"
      "🔴 *Balance Due:* ₹${balance}\n\n"
      "Thank you for choosing Laxmi Boutique! ✨"
    );
  }

  // 2. कस्टमर के नंबर पर सीधे व्हाट्सएप विंडो ओपन करने का यूआरएल लिंक 📱
  String getWhatsAppUrl(String mobile, Map<String, dynamic> order) {
    final message = _buildOrderMessage(order);
    
    // मोबाइल नंबर को कंट्री कोड (+91) के साथ साफ़ करना
    String cleanMobile = mobile.replaceAll(RegExp(r'[^0-9]'), '');
    if (!cleanMobile.startsWith('91') && cleanMobile.length == 10) {
      cleanMobile = '91$cleanMobile';
    }

    return "https://wa.me";
  }

  /// Schedule reminder (Future Feature)
  Future<void> scheduleOrderReminder({
    required int orderId,
    required String title,
    required String body,
    required DateTime scheduleTime,
  }) async {
    debugPrint(
      "Reminder Scheduled -> "
      "Order: $orderId | "
      "Title: $title | "
      "Time: $scheduleTime",
    );
  }

  /// Show instant notification (Future Feature)
  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    debugPrint(
      "Instant Notification -> "
      "$title : $body",
    );
  }

  /// Cancel one reminder
  Future<void> cancelNotification(int id) async {
    debugPrint("Notification Cancelled -> $id");
  }

  /// Cancel all reminders
  Future<void> cancelAllNotifications() async {
    debugPrint("All Notifications Cancelled");
  }
}

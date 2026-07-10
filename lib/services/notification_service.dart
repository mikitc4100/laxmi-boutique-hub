import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  /// Initialize notification service
  Future<void> init() async {
    debugPrint("Notification Service Initialized");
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
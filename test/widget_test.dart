import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:laxmi_boutique/main.dart';
import 'package:laxmi_boutique/services/database_service.dart';
import 'package:laxmi_boutique/services/receipt_service.dart';

void main() {
  setUpAll(() async {
    // Initialize Hive in memory/current directory for testing
    Hive.init('.');
    
    // Open the boxes needed by the HomeScreen
    await Hive.openBox(DatabaseService.orderBox);
    await Hive.openBox(DatabaseService.customerBox);
    await Hive.openBox(DatabaseService.measurementBox);
    await Hive.openBox(DatabaseService.paymentBox);
    await Hive.openBox(DatabaseService.designBox);
  });

  testWidgets('Laxmi Boutique app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LaxmiBoutiqueApp());
    await tester.pumpAndSettle();

    // Verify that our app renders the main components
    expect(find.text('Laxmi Boutique'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
  });

  test('receipt generation produces a PDF payload', () async {
    final order = {
      'orderId': 'ORD-001',
      'customerName': 'Test Customer',
      'mobile': '9999999999',
      'address': 'Test address',
      'designs': [
        {
          'name': 'Kurti',
          'path': '',
          'price': 1200,
          'quantity': 1,
        }
      ],
      'subtotal': 1200,
      'discount': 0,
      'advance': 200,
      'balance': 1000,
      'orderDate': DateTime.now().toIso8601String(),
      'deliveryDate': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
      'status': 'Pending',
    };

    final bytes = await ReceiptService.generateReceiptPdf(order);
    expect(bytes, isNotEmpty);
  });
}

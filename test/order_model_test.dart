import 'package:flutter_test/flutter_test.dart';
import 'package:laxmi_boutique/models/order_model.dart';

void main() {
  test('parses legacy order items and preserves defaults for new fields', () {
    final order = OrderModel.fromMap({
      'orderId': 'ORD-1',
      'customerName': 'Asha',
      'mobile': '9999999999',
      'address': 'Delhi',
      'designs': [
        {
          'name': 'Suit Design',
          'path': '/tmp/suit.png',
          'price': '1200',
          'quantity': '2',
        }
      ],
      'subtotal': '2400',
      'discount': '0',
      'advance': '500',
      'balance': '1900',
      'orderDate': '2026-07-18T00:00:00.000',
      'deliveryDate': '2026-07-25T00:00:00.000',
      'status': 'Pending',
    });

    expect(order.designs, hasLength(1));
    final item = order.designs.single;
    expect(item.name, 'Suit Design');
    expect(item.category, isEmpty);
    expect(item.measurement, isEmpty);
    expect(item.fitType, 'Regular');
    expect(item.notes, isEmpty);
    expect(item.total, 2400);
  });

  test('round-trips new item fields through toMap and fromMap', () {
    final item = OrderDesignItem(
      name: 'Blouse Stitching',
      path: '',
      price: 450,
      quantity: 1,
      category: 'Custom Stitching',
      measurement: {'chest': '36', 'waist': '30'},
      fitType: 'Slim',
      notes: 'Deep Neck',
      isCustomStitching: true,
    );

    final map = item.toMap();
    final parsed = OrderDesignItem.fromMap(map);

    expect(map['category'], 'Custom Stitching');
    expect(parsed.category, 'Custom Stitching');
    expect(parsed.measurement['chest'], '36');
    expect(parsed.fitType, 'Slim');
    expect(parsed.notes, 'Deep Neck');
    expect(parsed.isCustomStitching, isTrue);
  });
}

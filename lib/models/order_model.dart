class OrderDesignItem {
  final String name;
  final String path;
  final double price;
  final int quantity;
  final String category;
  final String designNumber;
  final Map<String, dynamic> measurement;
  final String fitType;
  final String notes;
  final bool isCustomStitching;

  const OrderDesignItem({
    required this.name,
    required this.path,
    required this.price,
    required this.quantity,
    this.category = "",
    this.designNumber = "",
    this.measurement = const {},
    this.fitType = "Regular",
    this.notes = "",
    this.isCustomStitching = false,
  });

  double get total => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "path": path,
      "price": price,
      "quantity": quantity,
      "category": category,
      "designNumber": designNumber,
      "measurement": Map<String, dynamic>.from(measurement),
      "fitType": fitType,
      "notes": notes,
      "isCustomStitching": isCustomStitching,
    };
  }

  factory OrderDesignItem.fromMap(Map map) {
    final rawMeasurement = map["measurement"];
    final measurement = rawMeasurement is Map
        ? Map<String, dynamic>.from(rawMeasurement)
        : <String, dynamic>{};

    return OrderDesignItem(
      name: map["name"]?.toString() ?? "",
      path: map["path"]?.toString() ?? "",
      price: double.tryParse(map["price"]?.toString() ?? "") ?? 0,
      quantity: int.tryParse(map["quantity"]?.toString() ?? "") ?? 1,
      category: map["category"]?.toString() ?? "",
      designNumber: map["designNumber"]?.toString() ?? "",
      measurement: measurement,
      fitType: map["fitType"]?.toString() ?? "Regular",
      notes: map["notes"]?.toString() ?? "",
      isCustomStitching: map["isCustomStitching"] == true,
    );
  }
}

class OrderModel {
  final String orderId;
  final String customerName;
  final String mobile;
  final String address;
  final List<OrderDesignItem> designs;
  final double subtotal;
  final double discount;
  final double advance;
  final double balance;
  final DateTime orderDate;
  final DateTime deliveryDate;
  final String status;

  const OrderModel({
    required this.orderId,
    required this.customerName,
    required this.mobile,
    required this.address,
    required this.designs,
    required this.subtotal,
    required this.discount,
    required this.advance,
    required this.balance,
    required this.orderDate,
    required this.deliveryDate,
    required this.status,
  });

  String get customerMobile => mobile;

  Map<String, dynamic> toMap() {
    return {
      "orderId": orderId,
      "customerName": customerName,
      "mobile": mobile,
      "address": address,
      "designs": designs.map((design) => design.toMap()).toList(),
      "subtotal": subtotal,
      "discount": discount,
      "advance": advance,
      "balance": balance,
      "orderDate": orderDate.toIso8601String(),
      "deliveryDate": deliveryDate.toIso8601String(),
      "status": status,
    };
  }

  factory OrderModel.fromMap(Map map) {
    final rawDesigns = map["designs"];
    final parsedDesigns = rawDesigns is List
        ? rawDesigns
            .whereType<Map>()
            .map((design) => OrderDesignItem.fromMap(design))
            .toList()
        : <OrderDesignItem>[];

    final legacyTotal =
        double.tryParse(map["totalAmount"]?.toString() ?? "") ?? 0;
    final parsedSubtotal = double.tryParse(map["subtotal"]?.toString() ?? "");
    final itemSubtotal = parsedDesigns.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );
    final subtotal = parsedSubtotal ??
        (itemSubtotal > 0 || legacyTotal == 0 ? itemSubtotal : legacyTotal);
    final discount = double.tryParse(map["discount"]?.toString() ?? "") ?? 0;
    final advance = double.tryParse(
          map["advance"]?.toString() ??
              map["advanceAmount"]?.toString() ??
              "",
        ) ??
        0;
    final balance = double.tryParse(
          map["balance"]?.toString() ??
              map["balanceAmount"]?.toString() ??
              "",
        ) ??
        (subtotal - discount - advance);

    return OrderModel(
      orderId: map["orderId"]?.toString() ?? "",
      customerName: map["customerName"]?.toString() ?? "",
      mobile: map["mobile"]?.toString() ?? "",
      address: map["address"]?.toString() ?? "",
      designs: parsedDesigns,
      subtotal: subtotal,
      discount: discount,
      advance: advance,
      balance: balance,
      orderDate: DateTime.tryParse(map["orderDate"]?.toString() ?? "") ??
          DateTime.now(),
      deliveryDate:
          DateTime.tryParse(map["deliveryDate"]?.toString() ?? "") ??
              DateTime.now(),
      status: map["status"]?.toString() ?? "Pending",
    );
  }
}

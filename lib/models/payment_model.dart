class PaymentModel {
  final String orderId;
  final double totalAmount;
  final double advanceAmount;
  final double balanceAmount;
  final String paymentStatus;

  PaymentModel({
    required this.orderId,
    required this.totalAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.paymentStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'totalAmount': totalAmount,
      'advanceAmount': advanceAmount,
      'balanceAmount': balanceAmount,
      'paymentStatus': paymentStatus,
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      orderId: map['orderId'],
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      advanceAmount: (map['advanceAmount'] ?? 0).toDouble(),
      balanceAmount: (map['balanceAmount'] ?? 0).toDouble(),
      paymentStatus: map['paymentStatus'] ?? 'Pending',
    );
  }
}
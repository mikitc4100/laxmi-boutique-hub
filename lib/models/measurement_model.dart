class MeasurementModel {
  final String orderId;

  // Blouse
  final String length;
  final String shoulder;
  final String chest;
  final String waist;
  final String sleeve;
  final String armHole;

  // Common
  final String notes;

  MeasurementModel({
    required this.orderId,
    required this.length,
    required this.shoulder,
    required this.chest,
    required this.waist,
    required this.sleeve,
    required this.armHole,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'length': length,
      'shoulder': shoulder,
      'chest': chest,
      'waist': waist,
      'sleeve': sleeve,
      'armHole': armHole,
      'notes': notes,
    };
  }

  factory MeasurementModel.fromMap(Map<String, dynamic> map) {
    return MeasurementModel(
      orderId: map['orderId'],
      length: map['length'] ?? '',
      shoulder: map['shoulder'] ?? '',
      chest: map['chest'] ?? '',
      waist: map['waist'] ?? '',
      sleeve: map['sleeve'] ?? '',
      armHole: map['armHole'] ?? '',
      notes: map['notes'] ?? '',
    );
  }
}
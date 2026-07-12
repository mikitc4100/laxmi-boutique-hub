class MeasurementModel {
  final String garmentType;
  final bool includeSalwar;
  final double? length;
  final double? chest;
  final double? waist;
  final double? hip;
  final double? bottomWidth;
  final double? armHole;
  final double? sleeves;
  final double? neck;
  final double? dartPoint;
  final double? salwarLength;
  final double? salwarWaist;
  final double? salwarBottomWidth;
  final String? notes;

  MeasurementModel({
    required this.garmentType,
    this.includeSalwar = false,
    this.length,
    this.chest,
    this.waist,
    this.hip,
    this.bottomWidth,
    this.armHole,
    this.sleeves,
    this.neck,
    this.dartPoint,
    this.salwarLength,
    this.salwarWaist,
    this.salwarBottomWidth,
    this.notes,
  });

  // Convert model to Map for Hive database storage
  Map<String, dynamic> toMap() {
    return {
      'garmentType': garmentType,
      'includeSalwar': includeSalwar,
      'length': length,
      'chest': chest,
      'waist': waist,
      'hip': hip,
      'bottomWidth': bottomWidth,
      'armHole': armHole,
      'sleeves': sleeves,
      'neck': neck,
      'dartPoint': dartPoint,
      'salwarLength': salwarLength,
      'salwarWaist': salwarWaist,
      'salwarBottomWidth': salwarBottomWidth,
      'notes': notes,
    };
  }

  // Create model from Hive database Map safely
  factory MeasurementModel.fromMap(Map<dynamic, dynamic> map) {
    return MeasurementModel(
      garmentType: map['garmentType'] ?? 'Kurti',
      includeSalwar: map['includeSalwar'] ?? false,
      length: map['length'] != null ? double.tryParse(map['length'].toString()) : null,
      chest: map['chest'] != null ? double.tryParse(map['chest'].toString()) : null,
      waist: map['waist'] != null ? double.tryParse(map['waist'].toString()) : null,
      hip: map['hip'] != null ? double.tryParse(map['hip'].toString()) : null,
      bottomWidth: map['bottomWidth'] != null ? double.tryParse(map['bottomWidth'].toString()) : null,
      armHole: map['armHole'] != null ? double.tryParse(map['armHole'].toString()) : null,
      sleeves: map['sleeves'] != null ? double.tryParse(map['sleeves'].toString()) : null,
      neck: map['neck'] != null ? double.tryParse(map['neck'].toString()) : null,
      dartPoint: map['dartPoint'] != null ? double.tryParse(map['dartPoint'].toString()) : null,
      salwarLength: map['salwarLength'] != null ? double.tryParse(map['salwarLength'].toString()) : null,
      salwarWaist: map['salwarWaist'] != null ? double.tryParse(map['salwarWaist'].toString()) : null,
      salwarBottomWidth: map['salwarBottomWidth'] != null ? double.tryParse(map['salwarBottomWidth'].toString()) : null,
      notes: map['notes'],
    );
  }
}

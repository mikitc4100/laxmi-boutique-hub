class MeasurementModel {
  final String garmentType;
  final double? length;
  final double? chest;
  final double? waist;
  final double? hip;           // शोल्डर की जगह हिप जोड़ा ✓
  final double? sleeve;
  final double? sleeveMori;    // स्लीव मोहरी जोड़ा ✓
  final double? armHole;
  final double? neckFront;
  final double? neckBack;
  final double? bottomLength;
  final double? bottomRound;
  final double? bottomWidth;    // बॉटम विड्थ जोड़ा ✓
  final double? thigh;
  final String? notes;

  const MeasurementModel({
    required this.garmentType,
    this.length,
    this.chest,
    this.waist,
    this.hip,
    this.sleeve,
    this.sleeveMori,
    this.armHole,
    this.neckFront,
    this.neckBack,
    this.bottomLength,
    this.bottomRound,
    this.bottomWidth,
    this.thigh,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      "garmentType": garmentType,
      "length": length,
      "chest": chest,
      "waist": waist,
      "hip": hip,
      "sleeve": sleeve,
      "sleeveMori": sleeveMori,
      "armHole": armHole,
      "neckFront": neckFront,
      "neckBack": neckBack,
      "bottomLength": bottomLength,
      "bottomRound": bottomRound,
      "bottomWidth": bottomWidth,
      "thigh": thigh,
      "notes": notes,
    };
  }

  factory MeasurementModel.fromMap(Map map) {
    return MeasurementModel(
      garmentType: map["garmentType"]?.toString() ?? "Blouse",
      length: double.tryParse(map["length"]?.toString() ?? ""),
      chest: double.tryParse(map["chest"]?.toString() ?? ""),
      waist: double.tryParse(map["waist"]?.toString() ?? ""),
      hip: double.tryParse(map["hip"]?.toString() ?? ""),
      sleeve: double.tryParse(map["sleeve"]?.toString() ?? ""),
      sleeveMori: double.tryParse(map["sleeveMori"]?.toString() ?? ""),
      armHole: double.tryParse(map["armHole"]?.toString() ?? ""),
      neckFront: double.tryParse(map["neckFront"]?.toString() ?? ""),
      neckBack: double.tryParse(map["neckBack"]?.toString() ?? ""),
      bottomLength: double.tryParse(map["bottomLength"]?.toString() ?? ""),
      bottomRound: double.tryParse(map["bottomRound"]?.toString() ?? ""),
      bottomWidth: double.tryParse(map["bottomWidth"]?.toString() ?? ""),
      thigh: double.tryParse(map["thigh"]?.toString() ?? ""),
      notes: map["notes"]?.toString() ?? "",
    );
  }
}

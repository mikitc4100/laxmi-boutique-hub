class CustomerModel {
  final String customerId;
  final String name;
  final String mobile;
  final String address;

  CustomerModel({
    required this.customerId,
    required this.name,
    required this.mobile,
    required this.address,
  });

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'name': name,
      'mobile': mobile,
      'address': address,
    };
  }

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      customerId: map['customerId'],
      name: map['name'],
      mobile: map['mobile'],
      address: map['address'],
    );
  }
}
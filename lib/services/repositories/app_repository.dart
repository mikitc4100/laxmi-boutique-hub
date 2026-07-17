abstract class AppRepository {
  Future<void> initialize();

  Future<void> saveCustomer({
    required String name,
    required String mobile,
    required String address,
  });

  Future<void> saveOrder(String id, Map<String, dynamic> order);

  Future<void> saveDesign(String id, Map<String, dynamic> design);

  List<Map<String, dynamic>> getAllCustomers();

  List<Map<String, dynamic>> getOrdersByCustomer(String customerMobile);
}

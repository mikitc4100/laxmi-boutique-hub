import 'package:flutter_test/flutter_test.dart';
import 'package:laxmi_boutique/services/backend_service.dart';

void main() {
  test('owner app defaults to the Hive-backed repository', () {
    expect(BackendService.backendMode, AppBackend.hive);
    expect(BackendService.currentRepository, isA<HiveRepository>());
  });
}

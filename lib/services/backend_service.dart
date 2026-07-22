import 'package:laxmi_boutique/services/database_service.dart';
import 'package:laxmi_boutique/services/repositories/app_repository.dart';
import 'package:laxmi_boutique/services/repositories/hive_repository.dart';
export 'package:laxmi_boutique/services/repositories/hive_repository.dart';

enum AppBackend { hive, firebase }

class BackendService {
  static AppBackend backendMode = AppBackend.hive;
  static AppRepository currentRepository = HiveRepository();

  static Future<void> initialize() async {
    await currentRepository.initialize();
    await DatabaseService.init();
  }

  static Future<void> switchToFirebase() async {
    backendMode = AppBackend.firebase;
    currentRepository = HiveRepository();
    await currentRepository.initialize();
  }
}

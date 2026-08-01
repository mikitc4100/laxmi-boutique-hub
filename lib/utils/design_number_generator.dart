import 'package:hive/hive.dart';

class DesignNumberGenerator {
  static Future<String> generate(String category) async {
    final box = Hive.box('settings');

    final key = "design_counter_$category";

    int start = _startNumber(category);

    int counter = box.get(key, defaultValue: start - 1);

    counter++;

    await box.put(key, counter);

    return "${_prefix(category)}$counter";
  }

  static int _startNumber(String category) {
    switch (category) {
      case "Neck Designs":
        return 101;

      case "Suits":
        return 101;

      case "Collar Designs":
        return 101;

      case "Blouse":
        return 101;

      case "Kurti":
        return 101;

      case "Pant Designs":
        return 301;

      case "Sleeves":
        return 101;

      case "Lehengas":
        return 101;

      case "Sarees":
        return 101;

      default:
        return 101;
    }
  }

  static String _prefix(String category) {
    switch (category) {
      case "Neck Designs":
        return "N-";

      case "Suits":
        return "S-";

      case "Collar Designs":
        return "C-";

      case "Blouse":
        return "B-";

      case "Kurti":
        return "K-";

      case "Pant Designs":
        return "P-";

      case "Sleeves":
        return "SL-";

      case "Lehengas":
        return "L-";

      case "Sarees":
        return "SR-";

      default:
        return "D-";
    }
  }
}
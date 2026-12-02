import 'package:shared_preferences/shared_preferences.dart';

/// Holds the one SharedPreferences instance used by the whole app.
class LocalStorage {
  LocalStorage._();

  static late SharedPreferences prefs;

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }
}

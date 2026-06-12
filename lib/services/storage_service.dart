import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String settingsBoxName = 'movex_settings';
  static const String authBoxName = 'movex_auth';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(authBoxName);
  }

  // Settings persistance
  static Future<void> saveThemeMode(bool isDarkMode) async {
    var box = Hive.box(settingsBoxName);
    await box.put('isDarkMode', isDarkMode);
  }

  static bool getThemeMode() {
    var box = Hive.box(settingsBoxName);
    return box.get('isDarkMode', defaultValue: false);
  }

  static Future<void> saveOnboardingCompleted() async {
    var box = Hive.box(settingsBoxName);
    await box.put('onboardingCompleted', true);
  }

  static bool isOnboardingCompleted() {
    var box = Hive.box(settingsBoxName);
    return box.get('onboardingCompleted', defaultValue: false);
  }

  // Auth persistance
  static Future<void> saveUserSession(String userJson) async {
    var box = Hive.box(authBoxName);
    await box.put('user_session', userJson);
  }

  static String? getUserSession() {
    var box = Hive.box(authBoxName);
    return box.get('user_session');
  }

  static Future<void> clearUserSession() async {
    var box = Hive.box(authBoxName);
    await box.delete('user_session');
  }
}

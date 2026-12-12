import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  final SharedPreferences preferences;
  bool darkMode;
  SettingsService(this.preferences)
    : darkMode = preferences.getBool('dark_mode') ?? false;

  Future<void> setDarkMode(bool value) async {
    final saved = await preferences.setBool('dark_mode', value);
    if (!saved) throw Exception('Could not save the theme. Please try again.');
    darkMode = value;
    notifyListeners();
  }
}

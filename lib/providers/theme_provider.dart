import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  static const String _darkModeKey = 'kampustrade_dark_mode';
  static const String _notificationsKey = 'kampustrade_push_notifications';

  ThemeMode _themeMode = ThemeMode.light;
  bool _pushNotificationsEnabled = true;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get pushNotificationsEnabled => _pushNotificationsEnabled;

  // AI-assisted: Google Antigravity, see AI Log #4
  Future<void> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDark = prefs.getBool(_darkModeKey) ?? false;
      final pushOn = prefs.getBool(_notificationsKey) ?? true;
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      _pushNotificationsEnabled = pushOn;
      notifyListeners();
    } catch (_) {
      // Fallback to defaults if SharedPreferences is unavailable (e.g. unit tests).
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkModeKey, isDark);
    } catch (_) {}
  }

  Future<void> togglePushNotifications(bool enabled) async {
    _pushNotificationsEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notificationsKey, enabled);
    } catch (_) {}
  }
}

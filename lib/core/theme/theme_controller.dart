import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemeController extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  ThemeMode themeMode = ThemeMode.system;

  bool get isDarkMode => themeMode == ThemeMode.dark;

  Future<void> init() async {
    final savedTheme = await _storage.read(key: 'theme_mode');

    if (savedTheme == 'dark') {
      themeMode = ThemeMode.dark;
    } else if (savedTheme == 'light') {
      themeMode = ThemeMode.light;
    } else {
      themeMode = ThemeMode.system;
    }

    notifyListeners();
  }

  Future<void> toggleTheme() async {
    if (themeMode == ThemeMode.dark) {
      themeMode = ThemeMode.light;
      await _storage.write(key: 'theme_mode', value: 'light');
    } else {
      themeMode = ThemeMode.dark;
      await _storage.write(key: 'theme_mode', value: 'dark');
    }

    notifyListeners();
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotify_clone/theme/dark_mode.dart';
import 'package:spotify_clone/theme/light_mode.dart';

class ThemeProvider extends ChangeNotifier {
  //initially light mode
  ThemeData _themeData = lightMode;
  static const String _themeKey = 'theme_mode';

  //get theme
  ThemeData get themeData => _themeData;

  //is dark mode
  bool get isDarkMode => _themeData == darkMode;

  //constructor to load saved theme
  ThemeProvider() {
    _loadTheme();
  }

  //load saved theme from shared preferences
  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDark = prefs.getBool(_themeKey) ?? false;
      _themeData = isDark ? darkMode : lightMode;
      notifyListeners();
    } catch (e) {
      print('Error loading theme: $e');
    }
  }

  //save theme to shared preferences
  Future<void> _saveTheme(bool isDark) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_themeKey, isDark);
    } catch (e) {
      print('Error saving theme: $e');
    }
  }

  //set theme
  set themeData(ThemeData themeData) {
    _themeData = themeData;
    _saveTheme(_themeData == darkMode);
    notifyListeners();
  }

  //toggle between dark and light
  void toggleTheme() {
    if (_themeData == lightMode) {
      themeData = darkMode;
    } else {
      themeData = lightMode;
    }
  }
}

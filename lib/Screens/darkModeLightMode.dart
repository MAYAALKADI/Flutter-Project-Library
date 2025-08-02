import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

Future<void> loadThemeMode() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? theme = prefs.getString('themeMode');

  if (theme == 'dark') {
    themeNotifier.value = ThemeMode.dark;
  } else {
    themeNotifier.value = ThemeMode.light;
  }
}

Future<void> saveThemeMode(ThemeMode mode) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('themeMode', mode == ThemeMode.dark ? 'dark' : 'light');
}

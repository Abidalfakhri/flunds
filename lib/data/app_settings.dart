import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/theme_controller.dart';

enum TextSize { small, normal, large }

/// Pengaturan khusus aplikasi (bukan data usaha). Disimpan di perangkat.
class AppSettings extends ChangeNotifier {
  static const _kTheme = 'themeMode';
  static const _kHide = 'hideBalance';
  static const _kAi = 'aiEnabled';
  static const _kText = 'textSize';

  SharedPreferences? _prefs;

  bool hideBalance = false;
  bool aiEnabled = true;
  TextSize textSize = TextSize.normal;

  double get textScale {
    switch (textSize) {
      case TextSize.small:
        return 0.92;
      case TextSize.normal:
        return 1.0;
      case TextSize.large:
        return 1.14;
    }
  }

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _prefs = p;
      hideBalance = p.getBool(_kHide) ?? false;
      aiEnabled = p.getBool(_kAi) ?? true;
      textSize = TextSize.values.firstWhere(
        (e) => e.name == p.getString(_kText),
        orElse: () => TextSize.normal,
      );
      final mode = ThemeMode.values.firstWhere(
        (e) => e.name == p.getString(_kTheme),
        orElse: () => ThemeMode.system,
      );
      themeController.setMode(mode);
    } catch (_) {
      // Tanpa penyimpanan, aplikasi tetap jalan dengan nilai bawaan.
    }
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeController.setMode(mode);
    _prefs?.setString(_kTheme, mode.name);
    notifyListeners();
  }

  void setHideBalance(bool value) {
    hideBalance = value;
    _prefs?.setBool(_kHide, value);
    notifyListeners();
  }

  void setAiEnabled(bool value) {
    aiEnabled = value;
    _prefs?.setBool(_kAi, value);
    notifyListeners();
  }

  void setTextSize(TextSize value) {
    textSize = value;
    _prefs?.setString(_kText, value.name);
    notifyListeners();
  }
}

final appSettings = AppSettings();

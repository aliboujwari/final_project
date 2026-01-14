import 'package:flutter/material.dart';

// مزود الثيم (Theme Provider) - المسؤول عن إدارة وضع المظهر (فاتح أو داكن) في التطبيق
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system; // الوضع الافتراضي هو وضع النظام

  ThemeMode get themeMode => _themeMode; // الحصول على وضع المظهر الحالي

  // دالة لتبديل الثيم بين الفاتح والداكن
  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // إشعار الواجهات لتحديث مظهرها
  }

  // دالة لتحديد وضع مظهر معين
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
}

import 'package:flutter/material.dart';

/// جميع الألوان المستخدمة في التطبيق
class AppColors {
  // الألوان الأساسية
  static const Color primary = Colors.blue;
  static const Color primaryAccent = Colors.blueAccent;

  // ألوان الخلفيات
  static const Color lightBackground = Color(0xFFF5F5F5); // مكافئ لـ grey[100]
  static const Color darkBackground = Color(0xFF212121);  // مكافئ لـ grey[900]

  // ألوان الإدخال
  static const Color inputFillLight = Colors.white;
  static const Color inputFillDark = Color(0xFF424242); // مكافئ لـ grey[800]

  // نصوص
  static const Color textDark = Colors.black87;
  static const Color textMediumDark = Colors.black54;
  static const Color textLight = Colors.white;
  static const Color textMediumLight = Colors.white70;
}

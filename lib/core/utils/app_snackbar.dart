import 'package:flutter/material.dart';

class AppSnackBar {
  // الطريقة العامة لإظهار أي SnackBar
  static void show(
    BuildContext context, {
    required String message,
    Color backgroundColor = Colors.black87,
    int durationSeconds = 2,
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: backgroundColor,
        duration: Duration(seconds: durationSeconds),
        action: action,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  // نمط النجاح ✅
  static void success(
    BuildContext context,
    String message, {
    int durationSeconds = 2,
  }) {
    show(
      context,
      message: message,
      backgroundColor: Colors.green,
      durationSeconds: durationSeconds,
    );
  }

  // نمط الخطأ ❌
  static void error(
    BuildContext context,
    String message, {
    int durationSeconds = 2,
  }) {
    show(
      context,
      message: message,
      backgroundColor: Colors.red,
      durationSeconds: durationSeconds,
    );
  }

  // نمط التحذير ⚠️
  static void warning(
    BuildContext context,
    String message, {
    int durationSeconds = 2,
  }) {
    show(
      context,
      message: message,
      backgroundColor: Colors.orange,
      durationSeconds: durationSeconds,
    );
  }
}

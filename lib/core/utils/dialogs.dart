import 'package:flutter/material.dart';

class AppDialogs {
  /// إظهار مربع حوار تأكيد مع عنوان ومحتوى
  static Future<bool?> showConfirmation(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            child: const Text("إلغاء"),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          ElevatedButton(
            child: const Text("تأكيد"),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
  }

  /// إظهار رسالة عامة (نجاح، خطأ، معلومات)
  static Future<void> showMessage({
    required BuildContext context,
    required String message,
    bool isSuccess = true,
    String? messageTitle,
  }) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(messageTitle ?? (isSuccess ? "نجاح" : "خطأ")),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text("موافق"),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  /// دوال مختصرة للنجاح والخطأ والمعلومات
  static Future<void> showSuccess(
    BuildContext context,
    String message, {
    String? title,
  }) {
    return showMessage(
      context: context,
      message: message,
      isSuccess: true,
      messageTitle: title,
    );
  }

  static Future<void> showError(
    BuildContext context,
    String message, {
    String? title,
  }) {
    return showMessage(
      context: context,
      message: message,
      isSuccess: false,
      messageTitle: title,
    );
  }

  static Future<void> showInfo(
    BuildContext context,
    String message, {
    String? title,
  }) {
    return showMessage(
      context: context,
      message: message,
      isSuccess: true,
      messageTitle: title ?? "معلومات",
    );
  }

  /// دالة لتأكيد الحذف لأي عنصر (منتج، مورد، إلخ)
  static Future<bool> confirmDelete(
    BuildContext context, {
    required String itemName,
  }) async {
    final result = await showConfirmation(
      context,
      title: "تأكيد الحذف",
      content: "هل تريد حذف $itemName؟",
    );
    return result ?? false;
  }
}

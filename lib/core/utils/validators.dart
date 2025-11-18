// lib/core/utils/validators.dart
class Validators {
  static String? validateNotEmpty(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName مطلوب";
    }
    return null;
  }

  /// التحقق من حقل التركيز: إلزامي ويقبل أرقام و /
  static String? validateStrength(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "التركيز مطلوب";
    }

    final pattern = RegExp(r'^[0-9/]+$');
    if (!pattern.hasMatch(value.trim())) {
      return "التركيز يجب أن يحتوي أرقام و / فقط";
    }

    return null;
  }

  static String? validateQuantity(int? value) {
  if (value == null) {
    return "الكمية مطلوبة";
  }

  if (value <= 0) {
    return "الكمية يجب أن تكون أكبر من صفر";
  }

  return null;
}
static String? validateBarcode(String? value) {
  if (value == null || value.isEmpty) return "الباركود مطلوب";
  if (!RegExp(r'^[0-9]+$').hasMatch(value)) return "الباركود يجب أن يحتوي أرقام فقط";
  if (value.length < 8) return "الباركود قصير جداً";
  return null;
}

static String? validateExpiryDate(String? value) {
  if (value == null || value.isEmpty) return "تاريخ الانتهاء مطلوب";
  final date = DateTime.tryParse(value);
  if (date == null) return "تاريخ غير صالح";
  if (date.isBefore(DateTime.now())) return "تاريخ منتهي الصلاحية";
  return null;
}

}

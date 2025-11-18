// lib/core/utils/text_helper.dart

/// دوال مساعدة لمعالجة النصوص العربية
class TextHelper {
  /// تطبيع النص العربي
  static String normalizeArabic(String input) {
    if (input.trim().isEmpty) return '';
    String text = input.trim();

    // إزالة التشكيل
    text = text.replaceAll(RegExp(r'[ًٌٍَُِّْٰـ]'), '');

    // توحيد الألف
    text = text.replaceAll(RegExp(r'[أإآٱ]'), 'ا');

    // توحيد الهاء والتاء المربوطة
    text = text.replaceAll('ة', 'ه');

    // إزالة الرموز غير العربية وغير الرقمية
    text = text.replaceAll(RegExp(r'[^\u0600-\u06FF\s]'), '');

    // إزالة المسافات الزائدة
    text = text.replaceAll(RegExp(r'\s+'), ' ');

    return text.toLowerCase();
  }

  /// مقارنة نصين بعد التطبيع
  static bool equalsNormalized(String a, String b) {
    return normalizeArabic(a) == normalizeArabic(b);
  }

  /// فحص احتواء نص على آخر بعد التطبيع
  static bool containsNormalized(String source, String query) {
    return normalizeArabic(source).contains(normalizeArabic(query));
  }

  /// استخراج رمز التشخيص (أول كلمة قبل الفراغ)
  static String extractDiagnosisCode(String? diagnosis) {
    if (diagnosis == null || diagnosis.trim().isEmpty) return '';
    final parts = diagnosis.trim().split(' ');
    return parts.isNotEmpty ? parts.first : '';
  }
}

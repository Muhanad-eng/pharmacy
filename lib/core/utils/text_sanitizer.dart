/// أداة لتنظيف النصوص قبل الطباعة
class TextSanitizer {
  /// تنظف السطر من الرموز غير المدعومة في الطابعات الحرارية
  static String clean(String line) {
    return line
        // السماح فقط بالعربية، الإنجليزية، الأرقام، والمسافات وبعض الرموز البسيطة
        .replaceAll(RegExp(r'[^\x00-\x7F\u0600-\u06FF\s\d\-\*\:\،\.\(\)]'), '')
        .replaceAll('ـ', '-') // تمديد عربي
        .replaceAll('–', '-') // شرطة طويلة
        .replaceAll('—', '-') // شرطة مزدوجة
        .replaceAll('═', '-') // خطوط الجدول
        .replaceAll('▪', '*') // نقطة كبيرة
        .replaceAll('•', '*') // نقطة صغيرة
        .trim();
  }

  /// تنظيف قائمة من الأسطر دفعة واحدة
  static List<String> cleanAll(List<String> lines) {
    return lines.map((line) => clean(line)).toList();
  }
}

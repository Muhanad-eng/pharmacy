class DateUtilsHelper {
  /// تحويل التاريخ إلى صيغة 'yyyy-MM-dd'
  static String formatDate(DateTime date) {
    return "${date.year.toString().padLeft(4, '0')}-"
           "${date.month.toString().padLeft(2, '0')}-"
           "${date.day.toString().padLeft(2, '0')}";
  }

  /// حساب العمر من تاريخ الميلاد
  static int calculateAge(DateTime birthDate) {
    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// تحويل نص إلى DateTime
  static DateTime parseDate(String dateString) {
    return DateTime.parse(dateString);
  }
}

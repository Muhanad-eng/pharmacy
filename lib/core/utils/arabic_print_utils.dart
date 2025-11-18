import 'package:pharmacy_app_new/core/utils/date_utils.dart' as date_utils;
import 'package:pharmacy_app_new/domain/entities/enums/printer_type_extension.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/domain/entities/printer.dart';

/// أدوات مساعدة لتحضير البيانات العربية للطباعة
class ArabicPrintUtils {
  /// تحضير خطوط الطباعة للزيارة
  static List<String> prepareVisitLines({

    required Medicine medicine,
  }) {
    return [
      'تاريخ الزيارة: ${date_utils.DateUtilsHelper.formatDate(DateTime.now())}',
      'الدواء ${medicine.name}',
    ];
  }

  /// تحضير خطوط اختبار الطباعة
  static List<String> prepareTestLines(MyPrinterDevice device) {
    return [
      '=== اختبار الطباعة ===',
      'الجهاز: ${device.name}',
      'النوع: ${device.type.displayName}', // ✅ الآن سيعمل مع الـ Extension
      'الوقت: ${DateTime.now().toString()}',
      'الحالة: ✅ الجهاز جاهز',
      '=== نهاية الاختبار ===',
    ];
  }
}

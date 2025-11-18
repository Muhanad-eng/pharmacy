
import 'package:pharmacy_app_new/domain/entities/enums/printer_type.dart';
import 'package:pharmacy_app_new/domain/entities/printer.dart';

abstract class PrinterRepository {
  /// إضافة طابعة جديدة
  Future<int> addPrinter(MyPrinterDevice printer);

  /// تحديث بيانات طابعة موجودة
  Future<int> updatePrinter(MyPrinterDevice printer);

  /// حذف طابعة بواسطة الـ id
  Future<int> deletePrinter(int id);

  /// جلب جميع الطابعات
  Future<List<MyPrinterDevice>> getAllPrinters();

  /// جلب الطابعة الافتراضية إذا وجدت
  Future<MyPrinterDevice?> getDefaultPrinter();

  /// جلب الطابعات حسب النوع (bluetooth، usb، wifi، normal)
  Future<List<MyPrinterDevice>> getPrintersByType(DevicePrinterType type); // ✅ تغيير النوع

  /// تعيين طابعة كافتراضية
  Future<int> setDefaultPrinter(int printerId);

  /// جلب طابعة بواسطة الـ id
  Future<MyPrinterDevice?> getPrinterById(int id);

  /// التحقق من وجود طابعات
  Future<bool> hasPrinters();

  /// جلب الطابعات المرتبطة بعيادة محددة
  Future<List<MyPrinterDevice>> getPrintersByClinic(int clinicId);

  /// إعادة تعيين جميع الطابعات غير افتراضية
  Future<int> clearDefaultPrinters();
}
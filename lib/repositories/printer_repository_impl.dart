import 'package:pharmacy_app_new/data/database/printer_operations.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type_extension.dart';
import 'package:pharmacy_app_new/domain/entities/printer.dart';
import 'package:pharmacy_app_new/repositories/printer_repository.dart';

class PrinterRepositoryImpl implements PrinterRepository {
  final PrinterOperations database;

  PrinterRepositoryImpl(this.database);

  /// إضافة طابعة جديدة
  @override
  Future<int> addPrinter(MyPrinterDevice printer) async {
    return await database.addPrinter(
      name: printer.name,
      type: printer.type.value, // ✅ استخدام value بدلاً من name
      vendorId: printer.vendorId,
      productId: printer.productId,
      address: printer.address,
      clinicId: printer.clinicId,
      isDefault: printer.isDefault,
    );
  }

  /// تحديث بيانات طابعة موجودة
  @override
  Future<int> updatePrinter(MyPrinterDevice printer) async {
    if (printer.id == null) throw Exception('Printer id is null');

    return await database.updatePrinter(
      id: printer.id!,
      name: printer.name,
      type: printer.type.value, // ✅ استخدام value بدلاً من name
      vendorId: printer.vendorId,
      productId: printer.productId,
      address: printer.address,
      clinicId: printer.clinicId,
      isDefault: printer.isDefault,
    );
  }

  /// حذف طابعة بواسطة الـ id
  @override
  Future<int> deletePrinter(int id) async {
    return await database.deletePrinter(id);
  }

  /// جلب جميع الطابعات وتحويلها إلى Entity
  @override
  Future<List<MyPrinterDevice>> getAllPrinters() async {
    final maps = await database.getAllPrinters();
    return maps.map((e) => MyPrinterDevice(
      id: e['id'] as int?,
      name: e['name'] as String,
      type: DevicePrinterTypeExtension.fromString(e['type'] as String), // ✅ استخدام fromString
      vendorId: e['vendor_id'] as String?,
      productId: e['product_id'] as String?,
      address: e['address'] as String?,
      clinicId: e['clinic_id'] as int?,
      isDefault: (e['is_default'] as int? ?? 0) == 1,
    )).toList();
  }

  /// جلب الطابعة الافتراضية
  @override
  Future<MyPrinterDevice?> getDefaultPrinter() async {
    final map = await database.getDefaultPrinter();
    if (map != null) {
      return MyPrinterDevice(
        id: map['id'] as int?,
        name: map['name'] as String,
        type: DevicePrinterTypeExtension.fromString(map['type'] as String), // ✅ استخدام fromString
        vendorId: map['vendor_id'] as String?,
        productId: map['product_id'] as String?,
        address: map['address'] as String?,
        clinicId: map['clinic_id'] as int?,
        isDefault: (map['is_default'] as int? ?? 0) == 1,
      );
    }
    return null;
  }

  /// جلب الطابعات حسب النوع
  @override
  Future<List<MyPrinterDevice>> getPrintersByType(DevicePrinterType type) async { // ✅ تغيير النوع
    final maps = await database.getPrintersByType(type.value); // ✅ استخدام value
    return maps.map((e) => MyPrinterDevice(
      id: e['id'] as int?,
      name: e['name'] as String,
      type: DevicePrinterTypeExtension.fromString(e['type'] as String), // ✅ استخدام fromString
      vendorId: e['vendor_id'] as String?,
      productId: e['product_id'] as String?,
      address: e['address'] as String?,
      clinicId: e['clinic_id'] as int?,
      isDefault: (e['is_default'] as int? ?? 0) == 1,
    )).toList();
  }

  /// تعيين طابعة كافتراضية
  @override
  Future<int> setDefaultPrinter(int printerId) async {
    // أولاً: إلغاء التعيين الافتراضي من جميع الطابعات
    await clearDefaultPrinters();
    
    // ثانياً: تعيين الطابعة المحددة كافتراضية
    return await database.setPrinterAsDefault(printerId);
  }

  /// جلب طابعة بواسطة الـ id
  @override
  Future<MyPrinterDevice?> getPrinterById(int id) async {
    final map = await database.getPrinterById(id);
    if (map != null) {
      return MyPrinterDevice(
        id: map['id'] as int?,
        name: map['name'] as String,
        type: DevicePrinterTypeExtension.fromString(map['type'] as String), // ✅ استخدام fromString
        vendorId: map['vendor_id'] as String?,
        productId: map['product_id'] as String?,
        address: map['address'] as String?,
        clinicId: map['clinic_id'] as int?,
        isDefault: (map['is_default'] as int? ?? 0) == 1,
      );
    }
    return null;
  }

  /// التحقق من وجود طابعات
  @override
  Future<bool> hasPrinters() async {
    final printers = await getAllPrinters();
    return printers.isNotEmpty;
  }

  /// جلب الطابعات المرتبطة بعيادة محددة
  @override
  Future<List<MyPrinterDevice>> getPrintersByClinic(int clinicId) async {
    final maps = await database.getPrintersByClinic(clinicId);
    return maps.map((e) => MyPrinterDevice(
      id: e['id'] as int?,
      name: e['name'] as String,
      type: DevicePrinterTypeExtension.fromString(e['type'] as String), // ✅ استخدام fromString
      vendorId: e['vendor_id'] as String?,
      productId: e['product_id'] as String?,
      address: e['address'] as String?,
      clinicId: e['clinic_id'] as int?,
      isDefault: (e['is_default'] as int? ?? 0) == 1,
    )).toList();
  }

  /// إعادة تعيين جميع الطابعات غير افتراضية
  @override
  Future<int> clearDefaultPrinters() async {
    return await database.clearDefaultPrinters();
  }
}
import 'package:pharmacy_app_new/data/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';


class PrinterOperations {
   final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  // ===================== دوال الطابعات =====================
  Future<int> addPrinter({
    required String name,
    required String type,
    String? vendorId,
    String? productId,
    String? address,
    int? clinicId,
    bool isDefault = false,
  }) async {
    final dbConn = await _dbHelper.database;
    if (isDefault) {
      await dbConn.update('printers', {'is_default': 0});
    }
    return await dbConn.insert('printers', {'name': name, 'type': type, 'vendor_id': vendorId, 'product_id': productId, 'address': address, 'clinic_id': clinicId, 'is_default': isDefault ? 1 : 0}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updatePrinter({
    required int id,
    String? name,
    String? type,
    String? vendorId,
    String? productId,
    String? address,
    int? clinicId,
    bool? isDefault,
  }) async {
    final dbConn = await _dbHelper.database;
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (type != null) data['type'] = type;
    if (vendorId != null) data['vendor_id'] = vendorId;
    if (productId != null) data['product_id'] = productId;
    if (address != null) data['address'] = address;
    if (clinicId != null) data['clinic_id'] = clinicId;
    if (isDefault != null) {
      data['is_default'] = isDefault ? 1 : 0;
      if (isDefault) await dbConn.update('printers', {'is_default': 0}, where: 'id != ?', whereArgs: [id]);
    }
    return await dbConn.update('printers', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deletePrinter(int id) async {
    final dbConn = await _dbHelper.database;
    return await dbConn.delete('printers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllPrinters() async {
    final dbConn = await _dbHelper.database;
    return await dbConn.query('printers', orderBy: 'id DESC');
  }

  Future<Map<String, dynamic>?> getDefaultPrinter() async {
    final dbConn = await _dbHelper.database;
    final result = await dbConn.query('printers', where: 'is_default = 1');
    return result.isNotEmpty ? result.first : null;
  }

  Future<List<Map<String, dynamic>>> getPrintersByType(String type) async {
    final dbConn = await _dbHelper.database;
    return await dbConn.query('printers', where: 'type = ?', whereArgs: [type]);
  }
  // ===================== دوال الطابعات الجديدة =====================

/// تعيين طابعة كافتراضية
Future<int> setPrinterAsDefault(int printerId) async {
 final dbConn = await _dbHelper.database;
  
  // أولاً: إلغاء التعيين الافتراضي من جميع الطابعات
  await dbConn.update(
    'printers', 
    {'is_default': 0}
  );
  
  // ثانياً: تعيين الطابعة المحددة كافتراضية
  return await dbConn.update(
    'printers',
    {'is_default': 1},
    where: 'id = ?',
    whereArgs: [printerId],
  );
}

/// جلب طابعة بواسطة الـ id
Future<Map<String, dynamic>?> getPrinterById(int id) async {
 final dbConn = await _dbHelper.database;
  final result = await dbConn.query(
    'printers',
    where: 'id = ?',
    whereArgs: [id],
  );
  return result.isNotEmpty ? result.first : null;
}

/// جلب الطابعات المرتبطة بعيادة محددة
Future<List<Map<String, dynamic>>> getPrintersByClinic(int clinicId) async {
 final dbConn = await _dbHelper.database;
  return await dbConn.query(
    'printers',
    where: 'clinic_id = ?',
    whereArgs: [clinicId],
    orderBy: 'is_default DESC, name ASC',
  );
}

/// إعادة تعيين جميع الطابعات غير افتراضية
Future<int> clearDefaultPrinters() async {
  final dbConn = await _dbHelper.database;
  return await dbConn.update(
    'printers',
    {'is_default': 0},
  );
}

/// جلب الطابعة الافتراضية لعيادة محددة
Future<Map<String, dynamic>?> getDefaultPrinterByClinic(int clinicId) async {
 final dbConn = await _dbHelper.database;
  final result = await dbConn.query(
    'printers',
    where: 'clinic_id = ? AND is_default = 1',
    whereArgs: [clinicId],
  );
  return result.isNotEmpty ? result.first : null;
}

/// التحقق من وجود طابعات في النظام
Future<bool> hasPrinters() async {
  final dbConn = await _dbHelper.database;
  final result = await dbConn.rawQuery(
    'SELECT COUNT(*) as count FROM printers'
  );
  
  final count = result.first['count'];
  final intCount = int.tryParse(count.toString()) ?? 0;
  return intCount > 0;
}

  // ===================== دوال المزامنة المستقبلية =====================
  Future<void> syncPatients() async {}
  Future<void> syncVisits() async {}
}

import '../models/dispense_record_model.dart';
import 'database_helper.dart';

class DispenseOperations {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// إضافة سجل صرف مع خصم الكمية من المخزون
  Future<int> insertDispense(DispenseRecordModel record) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      // خصم الكمية من المخزون
     final updateCount = await txn.rawUpdate(
  'UPDATE medicines SET quantity = quantity - ? WHERE id = ? AND quantity >= ?',
  [record.quantity, record.medicineId, record.quantity],
);

if (updateCount == 0) {
  throw Exception('الكمية غير كافية في المخزون أو الدواء غير موجود');
}


      // إدراج سجل الصرف
      await txn.insert('dispense_records', record.toMap());
    });

 
    
    return 1;
  }

 

  /// تحديث سجل صرف مع تعديل المخزون
  Future<int> updateDispense(DispenseRecordModel oldRecord, DispenseRecordModel newRecord) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      // جلب المخزون الحالي للدواء
      final medResult = await txn.query(
  'medicines',
  where: 'id = ?',
  whereArgs: [oldRecord.medicineId], // يجب أن يحتوي oldRecord على barcode
);

      if (medResult.isEmpty) throw Exception('الدواء غير موجود');

      final currentQty = medResult.first['quantity'] as int;

      // حساب الفرق
      final qtyDiff = newRecord.quantity - oldRecord.quantity;
      if (currentQty < qtyDiff) throw Exception('الكمية غير كافية في المخزون');

      // تحديث المخزون
      await txn.rawUpdate(
        'UPDATE medicines SET quantity = quantity - ? WHERE id = ?',
        [qtyDiff, oldRecord.medicineId],
      );

      // تحديث سجل الصرف
      await txn.update(
        'dispense_records',
        newRecord.toMap(),
        where: 'id = ?',
        whereArgs: [oldRecord.id],
      );
    });

    return 1;
  }

  /// حذف سجل صرف مع إعادة الكمية للمخزون
  Future<int> deleteDispense(int id) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final result = await txn.query('dispense_records', where: 'id = ?', whereArgs: [id]);
      if (result.isEmpty) throw Exception('سجل الصرف غير موجود');

      final record = DispenseRecordModel.fromMap(result.first);

      // إعادة الكمية للمخزون
      await txn.rawUpdate(
        'UPDATE medicines SET quantity = quantity + ? WHERE id = ?',
        [record.quantity, record.medicineId],
      );

      // حذف السجل
      await txn.delete('dispense_records', where: 'id = ?', whereArgs: [id]);
    });

    return 1;
  }

  /// جلب جميع السجلات
  Future<List<DispenseRecordModel>> getAllDispenses() async {
    final db = await _dbHelper.database;
    final result = await db.query('dispense_records', orderBy: 'date DESC');
    return result.map((e) => DispenseRecordModel.fromMap(e)).toList();
  }

  /// جلب السجلات حسب فترة زمنية
  Future<List<DispenseRecordModel>> getDispensesByDateRange(String start, String end) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'dispense_records',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start, end],
      orderBy: 'date DESC',
    );
    return result.map((e) => DispenseRecordModel.fromMap(e)).toList();
  }
}
// lib/data/database/medicine_operations.dart
import '../../domain/entities/medicine.dart';
import '../models/medicine_model.dart';
import 'database_helper.dart';

class MedicineOperations {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // إضافة دواء جديد
  Future<int> insertMedicine(Medicine med) async {
    final db = await _dbHelper.database;
    final model = MedicineModel.fromEntity(med);
    return await db.insert('medicines', model.toMap());
  }

  // جلب جميع الأدوية
  Future<List<MedicineModel>> getAllMedicines() async {
  final db = await _dbHelper.database;
  final result = await db.query('medicines', orderBy: 'name ASC');
  return result.map((e) => MedicineModel.fromMap(e)).toList();
}


  // جلب دواء حسب id
  Future<Medicine?> getMedicineById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.query('medicines', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return MedicineModel.fromMap(result.first).toEntity();
    return null;
  }

  // جلب دواء حسب barcode
  Future<Medicine?> getMedicineByBarcode(String barcode) async {
    final db = await _dbHelper.database;
    final result = await db.query('medicines', where: 'barcode = ?', whereArgs: [barcode]);
    if (result.isNotEmpty) return MedicineModel.fromMap(result.first).toEntity();
    return null;
  }

  // تحديث دواء
  Future<int> updateMedicine(Medicine med) async {
    final db = await _dbHelper.database;
    final model = MedicineModel.fromEntity(med);
    return await db.update(
      'medicines',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [med.id],
    );
  }

  // حذف دواء
  Future<int> deleteMedicine(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('medicines', where: 'id = ?', whereArgs: [id]);
  }

  // البحث السريع حسب الاسم + الشكل + العيار
  Future<List<Medicine>> searchMedicines(String query) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'medicines',
      where: "name || ' ' || form || ' ' || IFNULL(strength, '') LIKE ?",
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
    );
    return result.map((e) => MedicineModel.fromMap(e).toEntity()).toList();
  }

 // جلب الأدوية القريبة من الانتهاء بين تاريخين
Future<List<Medicine>> getExpiringMedicines(String currentDate, String limitDate) async {
  final db = await _dbHelper.database;
  
  // ✅ تحقق من صحة التواريخ أولاً
  try {
    DateTime.parse(currentDate);
    DateTime.parse(limitDate);
  } catch (e) {
    print('❌ تواريخ غير صالحة: $currentDate, $limitDate');
    return [];
  }
  
  final result = await db.query(
    'medicines',
    where: 'expiryDate BETWEEN ? AND ?',
    whereArgs: [currentDate, limitDate],
    orderBy: 'expiryDate ASC',
  );
  
  print('🔍 عدد الأدوية القريبة من الانتهاء: ${result.length}');
  return result.map((e) => MedicineModel.fromMap(e).toEntity()).toList();
}
}

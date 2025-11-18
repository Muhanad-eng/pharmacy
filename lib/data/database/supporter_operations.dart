import '../../domain/entities/supporter.dart';
import '../models/support_model.dart';
import 'database_helper.dart';

class SupporterOperations {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // إضافة داعم جديد
  Future<int> insertSupporter(Supporter sup) async {
    final db = await _dbHelper.database;
    final model = SupporterModel.fromEntity(sup);
    return await db.insert('supporters', model.toMap());
  }

  // جلب جميع الداعمين
  Future<List<Supporter>> getAllSupporters() async {
    final db = await _dbHelper.database;
    final result = await db.query('supporters', orderBy: 'name ASC');
    return result.map((e) => SupporterModel.fromMap(e).toEntity()).toList();
  }

  // جلب داعم حسب id
  Future<Supporter?> getSupporterById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.query('supporters', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return SupporterModel.fromMap(result.first).toEntity();
    return null;
  }

  // تحديث داعم
  Future<int> updateSupporter(Supporter sup) async {
    final db = await _dbHelper.database;
    final model = SupporterModel.fromEntity(sup);
    return await db.update(
      'supporters',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [sup.id],
    );
  }

  // حذف داعم بعد التأكد أنه لا يوجد أدوية مرتبطة
  Future<int> deleteSupporter(int id) async {
    final db = await _dbHelper.database;

    // تحقق من وجود أدوية مرتبطة بالداعم
    final medicineCheck = await db.query(
      'medicines',
      where: 'supporterId = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (medicineCheck.isNotEmpty) {
      // إذا كان هناك دواء مرتبط، لا يمكن الحذف
      throw Exception('لا يمكن حذف هذا الداعم لأنه مرتبط بأدوية.');
    }

    return await db.delete('supporters', where: 'id = ?', whereArgs: [id]);
  }

  // البحث السريع حسب الاسم
  Future<List<Supporter>> searchSupporters(String query) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'supporters',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
    );
    return result.map((e) => SupporterModel.fromMap(e).toEntity()).toList();
  }
}

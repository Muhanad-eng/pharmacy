// lib/repositories/supporter_repository.dart
import 'package:pharmacy_app_new/data/database/supporter_operations.dart';
import '../domain/entities/supporter.dart';

class SupporterRepository {
  final SupporterOperations _dbOperations = SupporterOperations();

  /// جلب جميع الداعمين
  Future<List<Supporter>> getAllSupporters() async {
    return await _dbOperations.getAllSupporters();
  }

  /// جلب داعم حسب المعرف
  Future<Supporter?> getSupporterById(int id) async {
    return await _dbOperations.getSupporterById(id);
  }

  /// إضافة داعم جديد
  Future<void> insertSupporter(Supporter sup) async {
    await _dbOperations.insertSupporter(sup);
  }

  /// تحديث بيانات داعم
  Future<void> updateSupporter(Supporter sup) async {
    await _dbOperations.updateSupporter(sup);
  }

  /// حذف داعم
  Future<void> deleteSupporter(int id) async {
    await _dbOperations.deleteSupporter(id);
  }
}

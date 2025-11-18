import '../domain/entities/dispense_record.dart';
import '../data/models/dispense_record_model.dart';
import '../data/database/dispense_operations.dart';

class DispenseRepository {
  final DispenseOperations _dbOperations = DispenseOperations();

  /// جلب جميع الصرفيات
  Future<List<DispenseRecord>> getAllDispenses() async {
    final records = await _dbOperations.getAllDispenses();
    return records.map((e) => e.toEntity()).toList();
  }
  

  /// جلب الصرفيات بين تاريخين
  Future<List<DispenseRecord>> getDispensesByDateRange(String start, String end) async {
    final records = await _dbOperations.getDispensesByDateRange(start, end);
    return records.map((e) => e.toEntity()).toList();
  }

  /// إضافة صرف جديد
  Future<void> insertDispense(DispenseRecord record) async {
    final model = DispenseRecordModel.fromEntity(record);
    await _dbOperations.insertDispense(model);
  }

  /// تعديل صرف موجود
  Future<void> updateDispense(DispenseRecord oldRecord, DispenseRecord newRecord) async {
    final oldModel = DispenseRecordModel.fromEntity(oldRecord);
    final newModel = DispenseRecordModel.fromEntity(newRecord);
    await _dbOperations.updateDispense(oldModel, newModel);
  }

  /// حذف صرف
  Future<void> deleteDispense(int id) async {
    await _dbOperations.deleteDispense(id);
  }
}

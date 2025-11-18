// lib/repositories/medicine_repository.dart
import 'package:pharmacy_app_new/data/database/medicine_operations.dart';

import '../domain/entities/medicine.dart';

class MedicineRepository {
  final MedicineOperations _dbOperations = MedicineOperations();

  /// جلب جميع الأدوية
  Future<List<Medicine>> getAllMedicines() async {
    return await _dbOperations.getAllMedicines();
  }

  /// جلب دواء حسب المعرف
  Future<Medicine?> getMedicineById(int id) async {
    return await _dbOperations.getMedicineById(id);
  }

  /// جلب دواء حسب الباركود
  Future<Medicine?> getMedicineByBarcode(String barcode) async {
    return await _dbOperations.getMedicineByBarcode(barcode);
  }

  /// إضافة دواء جديد
  Future<void> insertMedicine(Medicine med) async {
    await _dbOperations.insertMedicine(med);
  }

  /// تحديث بيانات دواء
  Future<void> updateMedicine(Medicine med) async {
    await _dbOperations.updateMedicine(med);
  }

  /// حذف دواء
  Future<void> deleteMedicine(int id) async {
    await _dbOperations.deleteMedicine(id);
  }

  /// البحث المتقدم حسب الاسم + الشكل + العيار
 Future<List<Medicine>> searchMedicines(String query) async {
  return await _dbOperations.searchMedicines(query);
}

  /// جلب الأدوية التي ستنتهي صلاحيتها خلال عدد معين من الأيام (الافتراضي 30)
 Future<List<Medicine>> getMedicinesNearExpiry({int days = 30}) async {
  final now = DateTime.now().toString().substring(0, 10);
  final limitDate = DateTime.now().add(Duration(days: days)).toString().substring(0, 10);
  return await _dbOperations.getExpiringMedicines(now, limitDate);
}
}

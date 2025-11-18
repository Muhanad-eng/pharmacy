// lib/presentation/cubit/medicine_cubit/medicine_cubit.dart
import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import '../../../domain/entities/medicine.dart';
import '../../../repositories/medicine_repository.dart';
import 'medicine_state.dart';

class MedicineCubit extends Cubit<MedicineState> {
  final MedicineRepository _repository;
  final List<Medicine> _allMedicines = [];
  bool _isInitialized = false;

  MedicineCubit(this._repository) : super(const MedicineInitial());

  /// تحميل كل الأدوية مع ضمان الإكمال
  Future<void> loadMedicines() async {
    emit(const MedicineLoading());
    try {
      final medicines = await _repository.getAllMedicines();
      _allMedicines
        ..clear()
        ..addAll(medicines);
      _isInitialized = true;
      emit(MedicineLoaded(medicines: List.unmodifiable(_allMedicines)));
    } catch (e, s) {
      if (kDebugMode) print("❌ loadMedicines: $e\n$s");
      emit(const MedicineError(message: "فشل تحميل الأدوية"));
    }
  }

  /// ✅ دالة جديدة: انتظار تحميل الأدوية
  Future<void> waitForMedicines() async {
    if (_isInitialized) return;
    
    final completer = Completer<void>();
    
    // استمع للتغيرات حتى يتم التحميل
    final subscription = stream.listen((state) {
      if (state is MedicineLoaded || state is MedicineError) {
        if (!completer.isCompleted) {
          completer.complete();
        }
      }
    });

    // إذا لم تكن مهيأة، قم بتحميلها
    if (!_isInitialized) {
      await loadMedicines();
    }

    await completer.future;
    subscription.cancel();
  }

  /// الحصول على الأدوية المحملة
  List<Medicine> get loadedMedicines {
    if (!_isInitialized) {
      print('⚠️ تحذير: محاولة الوصول للأدوية قبل تحميلها');
    }
    return List.unmodifiable(_allMedicines);
  }

  /// تحميل الأدوية القريبة من الانتهاء
  Future<void> loadNearExpiry({int days = 30}) async {
    emit(const MedicineLoading());
    try {
      final medicines = await _repository.getMedicinesNearExpiry(days: days);
      emit(MedicineLoaded(medicines: List.unmodifiable(medicines)));
    } catch (e, s) {
      if (kDebugMode) print("❌ loadNearExpiry: $e\n$s");
      emit(const MedicineError(message: "فشل جلب الأدوية القريبة من الانتهاء"));
    }
  }

  /// التحقق من الباركود المكرر
  bool isBarcodeDuplicate(String barcode, [int? editingId]) {
    return _allMedicines.any((m) => m.barcode == barcode && m.id != editingId);
  }

  /// إضافة دواء جديد
  Future<void> addMedicine(Medicine med) async {
    try {
      if (isBarcodeDuplicate(med.barcode)) {
        emit(const MedicineError(message: "الباركود موجود مسبقاً"));
        return;
      }
      await _repository.insertMedicine(med);
      await loadMedicines();
      emit(const MedicineOperationSuccess(message: "تمت إضافة الدواء بنجاح"));
    } catch (e, s) {
      if (kDebugMode) print("❌ addMedicine: $e\n$s");
      emit(const MedicineError(message: "فشل إضافة الدواء"));
    }
  }

  /// تعديل دواء
  Future<void> updateMedicine(Medicine med) async {
    try {
      if (isBarcodeDuplicate(med.barcode, med.id)) {
        emit(const MedicineError(message: "الباركود مستخدم من دواء آخر"));
        return;
      }
      await _repository.updateMedicine(med);
      await loadMedicines();
      emit(const MedicineOperationSuccess(message: "تم تعديل الدواء بنجاح"));
    } catch (e, s) {
      if (kDebugMode) print("❌ updateMedicine: $e\n$s");
      emit(const MedicineError(message: "فشل تعديل الدواء"));
    }
  }

  /// حذف دواء
  Future<void> deleteMedicine(int id) async {
    try {
      await _repository.deleteMedicine(id);
      await loadMedicines();
      emit(const MedicineOperationSuccess(message: "تم حذف الدواء بنجاح"));
    } catch (e, s) {
      if (kDebugMode) print("❌ deleteMedicine: $e\n$s");
      emit(const MedicineError(message: "فشل حذف الدواء"));
    }
  }

  /// فلترة الأدوية حسب الاسم، الباركود، الشكل، العيار
  Future<void> searchMedicines(String query) async {
    emit(const MedicineLoading());
    try {
      final medicines = await _repository.searchMedicines(query);
      emit(MedicineLoaded(medicines: List.unmodifiable(medicines)));
    } catch (e, s) {
      if (kDebugMode) print("❌ searchMedicines: $e\n$s");
      emit(const MedicineError(message: "فشل البحث"));
    }
  }
}
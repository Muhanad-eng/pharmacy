import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pharmacy_app_new/data/models/dispense_record_model.dart';
import '../../../domain/entities/dispense_record.dart';
import '../../../domain/entities/medicine.dart';
import '../../../repositories/dispense_repository.dart';
import '../../../repositories/medicine_repository.dart';
import 'dispense_state.dart';

class DispenseCubit extends Cubit<DispenseState> {
  final DispenseRepository _dispenseRepo;
  final MedicineRepository _medicineRepo;

  List<Medicine> _medicines = [];
  bool _isLoading = false;

  DispenseCubit({
    required DispenseRepository dispenseRepo,
    required MedicineRepository medicineRepo,
  })  : _dispenseRepo = dispenseRepo,
        _medicineRepo = medicineRepo,
        super(const DispenseInitial());

  List<Medicine> get medicines => List.unmodifiable(_medicines);

  /// جلب كل الأدوية للمخزون
  Future<void> loadMedicines() async {
    try {
      _medicines = await _medicineRepo.getAllMedicines();
    } catch (e, s) {
      if (kDebugMode) print("❌ loadMedicines: $e\n$s");
    }
  }

  /// جلب كل الصرفيات
  Future<void> loadAllDispenses() async {
    if (_isLoading) return;
    
    _isLoading = true;
    emit(const DispenseLoading());
    
    try {
      final records = await _dispenseRepo.getAllDispenses();
      _isLoading = false;
      emit(DispenseLoaded(records: records));
    } catch (e, s) {
      _isLoading = false;
      if (kDebugMode) print("❌ loadAllDispenses: $e\n$s");
      emit(const DispenseError(message: "فشل تحميل الصرفيات"));
    }
  }

  /// جلب الصرفيات بين تاريخين
  Future<void> loadDispensesByDateRange(String start, String end) async {
    if (_isLoading) return;
    
    _isLoading = true;
    emit(const DispenseLoading());
    
    try {
      final records = await _dispenseRepo.getDispensesByDateRange(start, end);
      _isLoading = false;
      emit(DispenseLoaded(records: records));
    } catch (e, s) {
      _isLoading = false;
      if (kDebugMode) print("❌ loadDispensesByDateRange: $e\n$s");
      emit(const DispenseError(message: "فشل تحميل الصرفيات حسب التاريخ"));
    }
  }

  /// تحميل الصرفيات مع أو بدون نطاق تاريخ
  Future<void> loadDispenses({String? startDate, String? endDate}) async {
    if (startDate != null && endDate != null) {
      await loadDispensesByDateRange(startDate, endDate);
    } else {
      await loadAllDispenses();
    }
  }

  /// إضافة صرف بناءً على الباركود
  Future<void> addDispenseByBarcode({
    required String patientCode,
    required String barcode,
    required int quantity,
    required String dispenseType,
  }) async {
    if (_isLoading) return;
    
    _isLoading = true;
    emit(const DispenseSaving());
    
    try {
      final medicine = await _medicineRepo.getMedicineByBarcode(barcode);

      if (medicine == null) {
        _isLoading = false;
        emit(const DispenseError(message: "الدواء غير موجود لهذا الباركود"));
        return;
      }

      if (medicine.quantity < quantity) {
        _isLoading = false;
        emit(const DispenseError(message: "الكمية المطلوبة أكبر من المتوفر"));
        return;
      }

      final record = DispenseRecord(
        patientCode: patientCode,
        medicineId: medicine.id!,
        quantity: quantity,
        dispenseType: dispenseType,
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      );

      await _dispenseRepo.insertDispense(record);

      // تحديث المخزون
      await loadMedicines();

      _isLoading = false;
      // ✅ العودة للحالة السابقة مع رسالة نجاح
      if (state is DispenseLoaded) {
        final currentRecords = (state as DispenseLoaded).records;
        final updatedRecords = [record, ...currentRecords];
        emit(DispenseSuccess(
          records: updatedRecords,
          message: "تم صرف ${medicine.name} بنجاح",
        ));
      } else {
        final records = await _dispenseRepo.getAllDispenses();
        emit(DispenseSuccess(
          records: records,
          message: "تم صرف ${medicine.name} بنجاح",
        ));
      }
    } catch (e, s) {
      _isLoading = false;
      if (kDebugMode) print("❌ addDispenseByBarcode: $e\n$s");
      emit(DispenseError(message: "فشل إضافة عملية الصرف: ${e.toString()}"));
    }
  }

  /// إضافة عدة أصناف حسب الباركود
  Future<void> addDispensesByBarcode({
    required String patientCode,
    required List<Map<String, dynamic>> items,
    required String dispenseType,
  }) async {
    if (_isLoading) return;
    
    _isLoading = true;
    emit(const DispenseSaving());
    
    try {
      // التحقق من الكميات أولاً
      for (var item in items) {
        final Medicine med = item['medicine'] as Medicine;
        final int quantity = item['quantity'] as int;

        if (med.quantity < quantity) {
          _isLoading = false;
          emit(DispenseError(message: "الكمية المطلوبة من ${med.name} أكبر من المتوفر"));
          return;
        }
      }

      List<DispenseRecord> newRecords = [];
      
      // تنفيذ عمليات الصرف
      for (var item in items) {
        final Medicine med = item['medicine'] as Medicine;
        final int quantity = item['quantity'] as int;

        final record = DispenseRecord(
          patientCode: patientCode,
          medicineId: med.id!,
          quantity: quantity,
          dispenseType: dispenseType,
          date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        );

        await _dispenseRepo.insertDispense(record);
        newRecords.add(record);
      }

      await loadMedicines();
      
      _isLoading = false;
      // ✅ العودة للحالة السابقة مع رسالة نجاح
      if (state is DispenseLoaded) {
        final currentRecords = (state as DispenseLoaded).records;
        final updatedRecords = [...newRecords, ...currentRecords];
        emit(DispenseSuccess(
          records: updatedRecords,
          message: items.length == 1 
              ? "تم صرف دواء واحد بنجاح" 
              : "تم صرف ${items.length} أدوية بنجاح",
        ));
      } else {
        final records = await _dispenseRepo.getAllDispenses();
        emit(DispenseSuccess(
          records: records,
          message: items.length == 1 
              ? "تم صرف دواء واحد بنجاح" 
              : "تم صرف ${items.length} أدوية بنجاح",
        ));
      }
      
    } catch (e, s) {
      _isLoading = false;
      if (kDebugMode) print("❌ addDispensesByBarcode: $e\n$s");
      emit(DispenseError(message: "فشل إضافة عمليات الصرف: ${e.toString()}"));
    }
  }

  /// تحديث صرف
  Future<void> updateDispense(DispenseRecord record, int newQty, String newType) async {
    if (_isLoading) return;
    
    _isLoading = true;
    emit(const DispenseSaving());
    
    try {
      final med = _medicines.firstWhere((m) => m.id == record.medicineId);
      final qtyDiff = newQty - record.quantity;

      if (qtyDiff > med.quantity) {
        _isLoading = false;
        emit(const DispenseError(message: "الكمية غير كافية في المخزون"));
        return;
      }

      final updatedRecord = DispenseRecord(
        id: record.id,
        patientCode: record.patientCode,
        medicineId: record.medicineId,
        quantity: newQty,
        dispenseType: newType,
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      );
      
      await _dispenseRepo.updateDispense(record, updatedRecord);

      await loadMedicines();
      
      _isLoading = false;
      // ✅ إعادة تحميل البيانات بعد التحديث
      await loadAllDispenses();
      
    } catch (e, s) {
      _isLoading = false;
      if (kDebugMode) print("❌ updateDispense: $e\n$s");
      emit(DispenseError(message: "فشل تعديل عملية الصرف: ${e.toString()}"));
    }
  }

  /// حذف عملية صرف
  Future<void> deleteDispense(DispenseRecord record) async {
    if (_isLoading) return;
    
    _isLoading = true;
    emit(const DispenseSaving());
    
    try {
      await _dispenseRepo.deleteDispense(record.id!);
      await loadMedicines();
      
      _isLoading = false;
      // ✅ إعادة تحميل البيانات بعد الحذف
      await loadAllDispenses();
      
    } catch (e, s) {
      _isLoading = false;
      if (kDebugMode) print("❌ deleteDispense: $e\n$s");
      emit(DispenseError(message: "فشل حذف عملية الصرف: ${e.toString()}"));
    }
  }
///تصدير سي اس في
List<DispenseRecordModel> getExportModels(List<DispenseRecord> records) {
  return records.map((r) {
    return DispenseRecordModel(
      id: r.id,
      patientCode: r.patientCode,
      medicineId: r.medicineId,
      quantity: r.quantity,
      dispenseType: r.dispenseType,
      date: r.date,
     
    );
  }).toList();
}

Future<void> exportDispenseRecords() async {
  if (state is DispenseLoaded) {
    final records = (state as DispenseLoaded).records;

    final models = getExportModels(records);

    emit(DispenseExportReady(data: models));
  }
}


}
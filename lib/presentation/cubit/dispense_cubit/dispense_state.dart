import 'package:pharmacy_app_new/data/models/dispense_record_model.dart';
import 'package:pharmacy_app_new/domain/entities/dispense_record.dart';

abstract class DispenseState {
  const DispenseState();
}

class DispenseInitial extends DispenseState {
  const DispenseInitial();
}

class DispenseLoading extends DispenseState {
  const DispenseLoading();
}

class DispenseSaving extends DispenseState {
  const DispenseSaving();
}

class DispenseLoaded extends DispenseState {
  final List<DispenseRecord> records;
  const DispenseLoaded({required this.records});
}

// أضف خاصية message للحالة الناجحة
class DispenseSuccess extends DispenseState {
  final List<DispenseRecord> records;
  final String message; // ✅ إضافة هذه الخاصية
  const DispenseSuccess({required this.records, this.message = "تمت العملية بنجاح"});
}

class DispenseError extends DispenseState {
  final String message;
  const DispenseError({required this.message});
  
}
class DispenseExportReady extends DispenseState {
  final List<DispenseRecordModel> data;

  const DispenseExportReady({required this.data});
}


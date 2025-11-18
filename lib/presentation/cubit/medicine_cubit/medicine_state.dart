// lib/presentation/cubit/medicine_cubit/medicine_state.dart
import 'package:equatable/equatable.dart';
import '../../../domain/entities/medicine.dart';

abstract class MedicineState extends Equatable {
  const MedicineState();

  @override
  List<Object?> get props => [];
}

// الحالة الابتدائية
class MedicineInitial extends MedicineState {
  const MedicineInitial();
}

// حالة التحميل
class MedicineLoading extends MedicineState {
  const MedicineLoading();
}

// حالة الأدوية المحمّلة
class MedicineLoaded extends MedicineState {
  final List<Medicine> medicines;
  const MedicineLoaded({required this.medicines});

  @override
  List<Object?> get props => [medicines];
}

// حالة الخطأ
class MedicineError extends MedicineState {
  final String message;
  const MedicineError({required this.message});

  @override
  List<Object?> get props => [message];
}

// حالة نجاح العمليات (إضافة/تعديل/حذف)
class MedicineOperationSuccess extends MedicineState {
  final String message;
  const MedicineOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

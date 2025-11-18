// lib/presentation/cubit/supporter_cubit/supporter_state.dart
import 'package:equatable/equatable.dart';
import '../../../domain/entities/supporter.dart';

/// الحالات الخاصة بالداعمين
abstract class SupporterState extends Equatable {
  const SupporterState();

  @override
  List<Object?> get props => [];
}

/// الحالة الابتدائية
class SupporterInitial extends SupporterState {
  const SupporterInitial();
}

/// حالة التحميل
class SupporterLoading extends SupporterState {
  const SupporterLoading();
}

/// حالة تحميل الداعمين بنجاح
class SupporterLoaded extends SupporterState {
  final List<Supporter> supporters;
  const SupporterLoaded({required this.supporters});

  @override
  List<Object?> get props => [supporters];
}

/// حالة الخطأ
class SupporterError extends SupporterState {
  final String message;
  const SupporterError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// حالة نجاح عملية (إضافة / تعديل / حذف)
class SupporterOperationSuccess extends SupporterState {
  final String message;
  const SupporterOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

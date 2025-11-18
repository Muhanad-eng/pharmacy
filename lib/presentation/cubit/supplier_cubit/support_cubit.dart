// lib/presentation/cubit/supporter_cubit/supporter_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:pharmacy_app_new/presentation/cubit/supplier_cubit/supporter_state.dart';
import '../../../domain/entities/supporter.dart';
import '../../../repositories/supporter_repository.dart';


class SupporterCubit extends Cubit<SupporterState> {
  final SupporterRepository _repository;
  final List<Supporter> _allSupporters = [];

  SupporterCubit(this._repository) : super(const SupporterInitial());

  /// تحميل جميع الداعمين
  Future<void> loadSupporters() async {
    emit(const SupporterLoading());
    try {
      final supporters = await _repository.getAllSupporters();
      _allSupporters
        ..clear()
        ..addAll(supporters);
      emit(SupporterLoaded(supporters: List.unmodifiable(_allSupporters)));
    } catch (e, s) {
      if (kDebugMode) print("❌ loadSupporters: $e\n$s");
      emit(const SupporterError(message: "فشل تحميل الداعمين"));
    }
  }

  /// إضافة داعم جديد
  Future<void> addSupporter(Supporter supporter) async {
    try {
      await _repository.insertSupporter(supporter);
      await loadSupporters();
      emit(const SupporterOperationSuccess(message: "تمت إضافة الداعم بنجاح"));
    } catch (e, s) {
      if (kDebugMode) print("❌ addSupporter: $e\n$s");
      emit(const SupporterError(message: "فشل إضافة الداعم"));
    }
  }

  /// تعديل داعم
  Future<void> updateSupporter(Supporter supporter) async {
    try {
      await _repository.updateSupporter(supporter);
      await loadSupporters();
      emit(const SupporterOperationSuccess(message: "تم تعديل الداعم بنجاح"));
    } catch (e, s) {
      if (kDebugMode) print("❌ updateSupporter: $e\n$s");
      emit(const SupporterError(message: "فشل تعديل الداعم"));
    }
  }

  /// حذف داعم
  Future<void> deleteSupporter(int id) async {
    try {
      await _repository.deleteSupporter(id);
      await loadSupporters();
      emit(const SupporterOperationSuccess(message: "تم حذف الداعم بنجاح"));
    } catch (e, s) {
      if (kDebugMode) print("❌ deleteSupporter: $e\n$s");
      emit(const SupporterError(message: "فشل حذف الداعم"));
    }
  }

  /// فلترة الداعمين بالاسم
  void filterSupporters(String query) {
    final lowerQuery = query.toLowerCase();
    final filtered = query.isEmpty
        ? List.from(_allSupporters)
        : _allSupporters
            .where((s) => s.name.toLowerCase().contains(lowerQuery))
            .toList();

    emit(SupporterLoaded(supporters: List.unmodifiable(filtered)));
  }
}

import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app_new/core/services/medicine_import_service.dart';
import 'import_state.dart';

class ImportCubit extends Cubit<ImportState> {
  ImportCubit() : super(ImportInitial());

  Future<void> importMedicines(File file) async {
    emit(ImportLoading());
    try {
      final count = await MedicineImportService.importMedicinesFromExcel(file);
      emit(ImportSuccess(count));
    } catch (e) {
      emit(ImportFailure('فشل الاستيراد: ${e.toString()}'));
    }
  }

  void reset() => emit(ImportInitial());
}

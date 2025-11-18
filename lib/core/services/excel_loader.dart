import 'package:flutter/services.dart';
import 'package:excel/excel.dart';

class ExcelService {
  /// تحميل ملف Excel من الـ assets
  static Future<Excel> loadInitialExcel() async {
    try {
      final bytes = await rootBundle.load('assets/excel/initial_data.xlsx');
      final excel = Excel.decodeBytes(bytes.buffer.asUint8List());
      
      print('✅ تم تحميل ملف Excel بنجاح');
      print('📊 عدد الجداول: ${excel.tables.length}');
      
      for (var table in excel.tables.keys) {
        print('📋 الجدول: $table - الصفوف: ${excel.tables[table]?.rows.length}');
      }
      
      return excel;
    } catch (e) {
      print('❌ فشل تحميل ملف Excel: $e');
      throw Exception('فشل تحميل ملف Excel: $e');
    }
  }

  /// ✅ دالة بديلة مع معالجة أفضل للأخطاء
  static Future<Excel?> loadExcelSafely() async {
    try {
      final bytes = await rootBundle.load('assets/excel/initial_data.xlsx');
      return Excel.decodeBytes(bytes.buffer.asUint8List());
    } catch (e) {
      print('⚠️ تحذير: لم يتم تحميل ملف Excel - $e');
      return null;
    }
  }

  /// ✅ التحقق من وجود الملف قبل التحميل
  static Future<bool> checkExcelFileExists() async {
    try {
      await rootBundle.load('assets/excel/initial_data.xlsx');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// ✅ قراءة بيانات الأدوية من Excel
  static Future<List<Map<String, dynamic>>> readMedicinesFromExcel() async {
    try {
      final excel = await loadInitialExcel();
      final medicines = <Map<String, dynamic>>[];
      
      // افترض أن الجدول الأول هو للأدوية
      final table = excel.tables[excel.tables.keys.first];
      if (table == null || table.rows.length < 2) {
        throw Exception('لا توجد بيانات في ملف Excel');
      }

      // العناوين (الصف الأول)
      final headers = table.rows[0].map((cell) => cell?.value.toString()).toList();
      
      // البيانات (من الصف الثاني)
      for (int i = 1; i < table.rows.length; i++) {
        final row = table.rows[i];
        final medicine = <String, dynamic>{};
        
        for (int j = 0; j < headers.length; j++) {
          if (j < row.length && headers[j] != null) {
            medicine[headers[j]!] = row[j]?.value;
          }
        }
        
        medicines.add(medicine);
      }
      
      print('✅ تم قراءة ${medicines.length} دواء من Excel');
      return medicines;
    } catch (e) {
      print('❌ فشل قراءة البيانات من Excel: $e');
      rethrow;
    }
  }
}
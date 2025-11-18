import 'dart:io';
import 'package:excel/excel.dart';
import 'package:pharmacy_app_new/data/database/database_helper.dart';

class MedicineImportService {
  /// استيراد بيانات الأدوية من ملف Excel إلى قاعدة البيانات
  /// الأعمدة المطلوبة بالترتيب:
  /// [اسم الدواء, الباركود, الكمية, الشكل الصيدلاني, التركيز, تاريخ الانتهاء, اسم المورد]
  static Future<int> importMedicinesFromExcel(File file) async {
    try {
      print('📁 بدء استيراد ملف: ${file.path}');
      
      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);
      final DatabaseHelper dbService = DatabaseHelper.instance;
      final db = await dbService.database;

      int importedCount = 0;
      int skippedCount = 0;

      print('📋 عدد الجداول: ${excel.tables.length}');

      for (var table in excel.tables.keys) {
        final sheet = excel.tables[table]!;
        print('📊 معالجة الجدول "$table": ${sheet.rows.length} صف');

        for (int i = 1; i < sheet.rows.length; i++) {
          try {
            final row = sheet.rows[i];

            // التأكد من وجود جميع الأعمدة
            if (row.isEmpty || row.length < 7) {
              print('⚠️ الصف ${i + 1}: عدد الأعمدة غير كافي');
              skippedCount++;
              continue;
            }

            final name = row[0]?.value?.toString().trim() ?? '';
            final barcode = row[1]?.value?.toString().trim() ?? '';
            final quantity = int.tryParse(row[2]?.value?.toString().trim() ?? '0') ?? 0;
            final form = row[3]?.value?.toString().trim() ?? '';
            final strength = row[4]?.value?.toString().trim() ?? '';
            final expiryDateStr = row[5]?.value?.toString().trim() ?? '';
            final supporterName = row[6]?.value?.toString().trim() ?? '';

            // كل الحقول إلزامية
            if (name.isEmpty || barcode.isEmpty || quantity <= 0 || 
                form.isEmpty || strength.isEmpty || expiryDateStr.isEmpty || 
                supporterName.isEmpty) {
              print('⚠️ الصف ${i + 1}: بيانات ناقصة - $name');
              skippedCount++;
              continue;
            }

            // التحقق من التكرار حسب الباركود فقط
            final existing = await db.query(
              'medicines',
              where: 'barcode = ?',
              whereArgs: [barcode],
            );
            if (existing.isNotEmpty) {
              print('⚠️ الصف ${i + 1}: باركود مكرر - $barcode');
              skippedCount++;
              continue;
            }

            // التحقق من المورد وإضافة جديد إذا لم يكن موجودًا
            final supporterResult = await db.query(
              'supporters',
              where: 'name = ?',
              whereArgs: [supporterName],
            );

            int supporterId;
            if (supporterResult.isEmpty) {
              supporterId = await db.insert('supporters', {'name': supporterName});
              print('➕ تم إضافة مورد جديد: $supporterName');
            } else {
              supporterId = supporterResult.first['id'] as int;
            }

            // التحقق من صحة تاريخ الانتهاء
            DateTime? expiryDate;
            try {
              expiryDate = DateTime.parse(expiryDateStr);
              final now = DateTime.now();
              if (expiryDate.isBefore(now)) {
                print('⚠️ الصف ${i + 1}: منتهي الصلاحية - $name');
                skippedCount++;
                continue;
              }
            } catch (_) {
              print('⚠️ الصف ${i + 1}: تاريخ غير صالح - $expiryDateStr');
              skippedCount++;
              continue;
            }

            // إدخال الدواء في قاعدة البيانات
            final data = {
              'name': name,
              'barcode': barcode,
              'quantity': quantity,
              'form': form,
              'strength': strength,
              'expiryDate': expiryDate.toIso8601String(),
              'supporterId': supporterId,
            };

            await db.insert('medicines', data);
            importedCount++;
            print('✅ تم استيراد: $name');

          } catch (e) {
            print('❌ خطأ في الصف ${i + 1}: $e');
            skippedCount++;
          }
        }
      }

      print('🎯 النتيجة: تم استيراد $importedCount دواء، تم تخطي $skippedCount');
      return importedCount;

    } catch (e) {
      print('❌ فشل استيراد الملف: $e');
      rethrow;
    }
  }
}
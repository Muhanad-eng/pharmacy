// lib/presentation/cubit/printer_cubit/printer_cubit.dart
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_printer_platform_image_3/flutter_pos_printer_platform_image_3.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type.dart';
import 'package:pharmacy_app_new/domain/entities/printer.dart';
import 'package:pharmacy_app_new/repositories/printer_repository.dart';

import 'printer_state.dart';


class PrinterCubit extends Cubit<PrinterState> {
  final PrinterRepository repository;
  final PrinterManager _printerManager = PrinterManager.instance;

  PrinterCubit(this.repository) : super(const PrinterInitial());

  /// تحويل DevicePrinterType إلى PrinterType
  PrinterType _convertDeviceType(DevicePrinterType type) {
    switch (type) {
      case DevicePrinterType.bluetooth:
        return PrinterType.bluetooth;
      case DevicePrinterType.usb:
        return PrinterType.usb;
      case DevicePrinterType.network:
        return PrinterType.tcp;
      default:
        throw Exception('نوع الطابعة غير مدعوم للطباعة');
    }
  }

  /// تحميل كل الطابعات
  Future<void> loadPrinters({int? clinicId}) async {
    emit(const PrinterLoading());
    try {
      final printers = await repository.getAllPrinters();
      final defaultPrinter = await repository.getDefaultPrinter();

      final filteredPrinters = clinicId != null
          ? printers.where((p) => p.clinicId == clinicId).toList()
          : printers;

      emit(PrinterLoaded(filteredPrinters, defaultPrinter: defaultPrinter));
    } catch (e) {
      emit(PrinterError('فشل في تحميل الطابعات: $e'));
    }
  }

  /// إضافة طابعة جديدة
  Future<void> addPrinter(MyPrinterDevice printer) async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));
      final newPrinterId = await repository.addPrinter(printer);
      if (printer.isDefault) {
        await repository.setDefaultPrinter(newPrinterId);
      }
      await Future.delayed(const Duration(milliseconds: 200));
      await loadPrinters(clinicId: printer.clinicId);
    } catch (e) {
      final errorMsg = e.toString().contains('UNIQUE constraint')
          ? 'الطابعة موجودة مسبقاً'
          : 'فشل في إضافة الطابعة: $e';
      emit(PrinterError(errorMsg));
    }
  }

  /// تحديث الطابعة
  Future<void> updatePrinter(MyPrinterDevice printer) async {
    try {
      await repository.updatePrinter(printer);
      if (printer.isDefault) {
        await repository.setDefaultPrinter(printer.id!);
      }
      await loadPrinters(clinicId: printer.clinicId);
    } catch (e) {
      emit(PrinterError('فشل في تحديث الطابعة: $e'));
    }
  }

  /// حذف الطابعة
  Future<void> deletePrinter(MyPrinterDevice printer) async {
    try {
      await repository.deletePrinter(printer.id!);
      emit(PrinterDeleted(printer.id!));
      await loadPrinters(clinicId: printer.clinicId);
    } catch (e) {
      emit(PrinterError('فشل في حذف الطابعة: $e'));
    }
  }

  /// تعيين الطابعة الافتراضية
  Future<void> setDefaultPrinter(MyPrinterDevice printer) async {
    try {
      await repository.setDefaultPrinter(printer.id!);
      emit(DefaultPrinterSet(printer));
      await loadPrinters(clinicId: printer.clinicId);
    } catch (e) {
      emit(PrinterError('فشل في تعيين الطابعة الافتراضية: $e'));
    }
  }

  /// 🔍 البحث عن طابعات بلوتوث
  Future<void> discoverBluetoothPrinters({required BuildContext context}) async {
    emit(const PrinterLoading());
    try {
      final result = await showDialog<MyPrinterDevice>(
        context: context,
        builder: (ctx) => _buildManualBluetoothDialog(ctx),
      );
      if (result != null) {
        await addPrinter(result);
        emit(BluetoothPrintersDiscovered([result]));
      } else {
        emit(const BluetoothPrintersDiscovered([]));
      }
    } catch (e) {
      emit(PrinterError('فشل في إضافة طابعة البلوتوث: $e'));
    }
  }

  Widget _buildManualBluetoothDialog(BuildContext ctx) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.bluetooth, color: Colors.blue),
          SizedBox(width: 8),
          Text('إضافة طابعة بلوتوث'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الطابعة',
                hintText: 'مثال: طابعة بلوتوث حرارية',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: 'عنوان البلوتوث (MAC)',
                hintText: 'مثال: 00:11:22:33:44:55',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            _buildInstructionsCard(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            if (nameController.text.isNotEmpty && addressController.text.isNotEmpty) {
              final printer = MyPrinterDevice(
                name: nameController.text.trim(),
                type: DevicePrinterType.bluetooth,
                address: addressController.text.trim(),
              );
              Navigator.pop(ctx, printer);
            } else {
              _showValidationError(ctx);
            }
          },
          child: const Text('إضافة الطابعة'),
        ),
      ],
    );
  }

  Widget _buildInstructionsCard() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📋 تعليمات الإضافة:',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.blue[700],
              ),
            ),
            SizedBox(height: 8.h),
            _buildInstructionStep('1. اذهب إلى إعدادات البلوتوث في جهازك'),
            _buildInstructionStep('2. اقترن مع الطابعة المطلوبة'),
            _buildInstructionStep('3. أدخل اسم وعنوان الطابعة هنا'),
            _buildInstructionStep('4. انقر على "إضافة الطابعة"'),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(fontSize: 12.sp, color: Colors.blue[700])),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12.sp, color: Colors.blue[700]),
            ),
          ),
        ],
      ),
    );
  }

  void _showValidationError(BuildContext ctx) {
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: const Text('⚠️ يرجى ملء جميع الحقول المطلوبة'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// اقتران واختبار طابعة بلوتوث
  Future<void> pairBluetoothPrinter(MyPrinterDevice printer) async {
    try {
      emit(BluetoothPrinterPairing(printer));
      final type = _convertDeviceType(printer.type);
      await _printerManager.connect(
        type: type,
        model: BluetoothPrinterInput(
          name: printer.name,
          address: printer.address!,
        ),
      );
      final testBytes = [0x1B, 0x40];
      await _printerManager.send(type: type, bytes: testBytes);
      await _printerManager.disconnect(type: type);
      await addPrinter(printer);
      emit(BluetoothPrinterPaired(printer));
    } catch (e) {
      emit(PrinterError('فشل في اقتران الطابعة ${printer.name}: $e'));
    }
  }

  Future<void> testBluetoothPrinter(MyPrinterDevice printer) async {
    try {
      final type = _convertDeviceType(printer.type);
      await _printerManager.connect(
        type: type,
        model: BluetoothPrinterInput(
          name: printer.name,
          address: printer.address!,
        ),
      );
      final testBytes = [
        0x1B, 0x40,
        0x1B, 0x61, 0x01,
        ...'=== اختبار بلوتوث ===\n'.codeUnits,
        ...'الطابعة: ${printer.name}\n'.codeUnits,
        ...'النوع: بلوتوث\n'.codeUnits,
        ...'الحالة: ✅ نجاح\n'.codeUnits,
        0x1B, 0x69,
      ];
      await _printerManager.send(type: type, bytes: testBytes);
      await _printerManager.disconnect(type: type);
    } catch (e) {
      throw Exception('فشل اختبار الاتصال: $e');
    }
  }

  Future<void> addBluetoothPrinterManually({
    required String name,
    required String address,
    int? clinicId,
    bool isDefault = false,
  }) async {
    final printer = MyPrinterDevice(
      name: name,
      type: DevicePrinterType.bluetooth,
      address: address,
      clinicId: clinicId,
      isDefault: isDefault,
    );
    await addPrinter(printer);
  }

  Future<bool> checkBluetoothConnection(MyPrinterDevice printer) async {
    try {
      final type = _convertDeviceType(printer.type);
      await _printerManager.connect(
        type: type,
        model: BluetoothPrinterInput(
          name: printer.name,
          address: printer.address!,
        ),
      ).timeout(const Duration(seconds: 5));
      await _printerManager.disconnect(type: type);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> pairBluetoothPrinterWithTimeout(MyPrinterDevice printer) async {
    try {
      emit(BluetoothPrinterPairing(printer));
      final type = _convertDeviceType(printer.type);
      await _printerManager.connect(
        type: type,
        model: BluetoothPrinterInput(
          name: printer.name,
          address: printer.address!,
        ),
      ).timeout(const Duration(seconds: 15));
      final testBytes = [0x1B, 0x40];
      await _printerManager.send(type: type, bytes: testBytes)
          .timeout(const Duration(seconds: 5));
      await _printerManager.disconnect(type: type);
      await addPrinter(printer);
      emit(BluetoothPrinterPaired(printer));
    } on TimeoutException {
      emit(PrinterError('انتهت مهلة الاتصال - تأكد من قرب الطابعة وتفعيل البلوتوث'));
    } catch (e) {
      emit(PrinterError('فشل في اقتران الطابعة ${printer.name}: $e'));
    }
  }

  Future<void> loadPrintersByType(DevicePrinterType type, {int? clinicId}) async {
    emit(const PrinterLoading());
    try {
      final printers = await repository.getPrintersByType(type);
      final filteredPrinters = clinicId != null
          ? printers.where((p) => p.clinicId == clinicId).toList()
          : printers;
      final defaultPrinter = await repository.getDefaultPrinter();
      emit(PrinterLoaded(filteredPrinters, defaultPrinter: defaultPrinter));
    } catch (e) {
      emit(PrinterError('فشل في تحميل الطابعات حسب النوع: $e'));
    }
  }

  Future<void> loadPrintersByClinic(int clinicId) async {
    emit(const PrinterLoading());
    try {
      final printers = await repository.getPrintersByClinic(clinicId);
      final defaultPrinter = await repository.getDefaultPrinter();
      emit(PrinterLoaded(printers, defaultPrinter: defaultPrinter));
    } catch (e) {
      emit(PrinterError('فشل في تحميل طابعات العيادة: $e'));
    }
  }

  Future<void> loadDefaultPrinter() async {
    emit(const PrinterLoading());
    try {
      final defaultPrinter = await repository.getDefaultPrinter();
      if (defaultPrinter != null) {
        emit(PrinterLoaded([defaultPrinter], defaultPrinter: defaultPrinter));
      } else {
        emit(const PrinterLoaded([]));
      }
    } catch (e) {
      emit(PrinterError('فشل في تحميل الطابعة الافتراضية: $e'));
    }
  }

  Future<bool> hasPrinters() async {
    try {
      return await repository.hasPrinters();
    } catch (_) {
      return false;
    }
  }

  void reset() {
    emit(const PrinterInitial());
  }

  Future<MyPrinterDevice?> getPrinterById(int id) async {
    try {
      return await repository.getPrinterById(id);
    } catch (_) {
      return null;
    }
  }
}

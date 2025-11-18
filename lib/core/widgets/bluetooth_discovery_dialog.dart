// lib/presentation/widgets/bluetooth_discovery_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pharmacy_app_new/core/utils/app_snackbar.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type.dart';
import 'package:pharmacy_app_new/domain/entities/printer.dart';
import 'package:pharmacy_app_new/presentation/cubit/printer_cubit/printer_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/printer_cubit/printer_state.dart';


class BluetoothDiscoveryDialog extends StatefulWidget {
  const BluetoothDiscoveryDialog({Key? key}) : super(key: key);

  @override
  State<BluetoothDiscoveryDialog> createState() => _BluetoothDiscoveryDialogState();
}

class _BluetoothDiscoveryDialogState extends State<BluetoothDiscoveryDialog> {
  @override
  Widget build(BuildContext context) {
    return BlocListener<PrinterCubit, PrinterState>(
      listener: (context, state) {
        if (state is BluetoothPrinterPaired) {
          AppSnackBar.success(context, '✅ تم إضافة ${state.printer.name} بنجاح');
          Navigator.pop(context);
        } else if (state is PrinterError) {
          AppSnackBar.error(context, state.message);
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 16.h),
              _buildManualAddContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(Icons.bluetooth, size: 24.sp, color: Colors.blue),
        SizedBox(width: 8.w),
        Text(
          'إضافة طابعة بلوتوث',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildManualAddContent() {
    final nameController = TextEditingController();
    final addressController = TextEditingController();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'أدخل بيانات الطابعة يدوياً',
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
        ),
        SizedBox(height: 16.h),
        
        // حقل اسم الطابعة
        TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: 'اسم الطابعة',
            hintText: 'مثال: طابعة بلوتوث حرارية',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.print),
          ),
        ),
        SizedBox(height: 12.h),
        
        // حقل عنوان البلوتوث
        TextField(
          controller: addressController,
          decoration: InputDecoration(
            labelText: 'عنوان البلوتوث (MAC)',
            hintText: 'مثال: 00:11:22:33:44:55',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.bluetooth),
          ),
        ),
        SizedBox(height: 16.h),
        
        // بطاقة التعليمات
        _buildInstructionsCard(),
        SizedBox(height: 16.h),
        
        // أزرار الإجراءات
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            SizedBox(width: 8.w),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && addressController.text.isNotEmpty) {
                  _addBluetoothPrinter(
                    nameController.text.trim(),
                    addressController.text.trim(),
                  );
                } else {
                  AppSnackBar.error(context, '⚠️ يرجى ملء جميع الحقول');
                }
              },
              child: const Text('إضافة الطابعة'),
            ),
          ],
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
      padding: EdgeInsets.symmetric(vertical: 2.h),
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

  void _addBluetoothPrinter(String name, String address) {
    final printer = MyPrinterDevice(
      name: name,
      type: DevicePrinterType.bluetooth,
      address: address,
    );
    
    // إضافة الطابعة مباشرة
    context.read<PrinterCubit>().addPrinter(printer);
    
    // إغلاق الحوار بعد الإضافة
    Navigator.pop(context);
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/core/utils/app_snackbar.dart';
import 'package:pharmacy_app_new/presentation/cubit/barcode_cubit/barcode_cubit.dart';
import 'package:pharmacy_app_new/screens/barcode_screen.dart';

class BarcodeScanButton extends StatefulWidget {
  final Function(List<String>) onBarcodeDetected;
  final String buttonText;
  final TextEditingController controller;
  final bool allowMultiple;
  final int? editingMedicineId;

  const BarcodeScanButton({
    Key? key,
    required this.onBarcodeDetected,
    this.buttonText = "مسح الباركود",
    required this.controller,
    this.allowMultiple = false,
    this.editingMedicineId,
  }) : super(key: key);

  @override
  State<BarcodeScanButton> createState() => _BarcodeScanButtonState();
}

class _BarcodeScanButtonState extends State<BarcodeScanButton> {
  bool _isScanning = false;

  Future<void> _openScanner(BuildContext context) async {
    if (_isScanning) return;
    
    setState(() => _isScanning = true);
    
    print('🔘 بدء فتح الماسح الضوئي...');
    
    // ✅ الحصول على الـ Cubits قبل أي عمليات غير متزامنة
    final barcodeCubit = context.read<BarcodeCubit>();
    final medicineCubit = context.read<MedicineCubit>();
    
    final granted = await barcodeCubit.requestCameraPermission();
    print('📷 صلاحية الكاميرا: $granted');

    if (granted) {
      print('🚀 فتح شاشة المسح...');
      
      try {
        // ✅ استخدم await للحصول على النتائج مباشرة
        final List<String>? result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: barcodeCubit,
              child: BarcodeScanScreen(
                allowMultiple: widget.allowMultiple,
              ),
            ),
          ),
        );

        print('📦 النتيجة من الشاشة: $result');
        
        if (result != null && result.isNotEmpty) {
          widget.controller.text = result.join(", ");
          widget.onBarcodeDetected(result);

          // ✅ التحقق من التكرار مع التحقق من mounted
          if (widget.editingMedicineId != null && mounted) {
            for (var code in result) {
              if (medicineCubit.isBarcodeDuplicate(code, widget.editingMedicineId)) {
                AppSnackBar.warning(context, "⚠️ الباركود مكرر: $code");
                break; // توقف بعد أول باركود مكرر
              }
            }
          }
        } else {
          print('⚠️ لم يتم إرجاع أي نتائج');
          if (mounted) {
            AppSnackBar.warning(context, "لم يتم مسح أي باركود");
          }
        }
      } catch (e) {
        print('❌ خطأ أثناء المسح: $e');
        if (mounted) {
          AppSnackBar.error(context, "حدث خطأ أثناء المسح: $e");
        }
      }
    } else {
      print('❌ صلاحية الكاميرا مرفوضة');
      if (mounted) {
        AppSnackBar.error(context, "يرجى السماح بالوصول إلى الكاميرا لمسح الباركود");
      }
    }
    
    if (mounted) {
      setState(() => _isScanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: _isScanning 
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Icon(Icons.qr_code_scanner),
      label: Text(_isScanning ? "جاري المسح..." : widget.buttonText),
      onPressed: _isScanning ? null : () => _openScanner(context),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        backgroundColor: _isScanning ? Colors.grey : Colors.blue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
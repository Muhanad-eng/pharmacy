import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_pos_printer_platform_image_3/flutter_pos_printer_platform_image_3.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type.dart';
import 'package:pharmacy_app_new/domain/entities/printer.dart';
import 'package:pharmacy_app_new/presentation/cubit/printer_cubit/printer_cubit.dart';

import '../../core/constants/app_text_styles.dart';

class PrinterFormDialog extends StatefulWidget {
  final MyPrinterDevice? printer;
  const PrinterFormDialog({super.key, this.printer, int? clinicId});

  @override
  State<PrinterFormDialog> createState() => _PrinterFormDialogState();
}

class _PrinterFormDialogState extends State<PrinterFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _vendorController;
  late TextEditingController _productController;
  late TextEditingController _addressController;
  DevicePrinterType _selectedType = DevicePrinterType.usb;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.printer?.name ?? '');
    _vendorController = TextEditingController(text: widget.printer?.vendorId ?? '');
    _productController = TextEditingController(text: widget.printer?.productId ?? '');
    _addressController = TextEditingController(text: widget.printer?.address ?? '');
    _selectedType = widget.printer?.type ?? DevicePrinterType.usb;
    _isDefault = widget.printer?.isDefault ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _vendorController.dispose();
    _productController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.printer == null ? 'إضافة طابعة' : 'تعديل الطابعة',
        style: AppTextStyles.bodyLarge.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h)
              .copyWith(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // اسم الطابعة
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'اسم الطابعة'),
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 14.sp),
                  validator: (value) => value == null || value.isEmpty
                      ? 'الرجاء إدخال اسم الطابعة'
                      : null,
                ),
                SizedBox(height: 12.h),

                // نوع الطابعة
                DropdownButtonFormField<DevicePrinterType>(
                  value: _selectedType,
                  items: DevicePrinterType.values
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(
                            t.name,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedType = val);
                  },
                  decoration: const InputDecoration(labelText: 'نوع الطابعة'),
                ),
                SizedBox(height: 12.h),

                // حقول USB
                if (_selectedType ==DevicePrinterType.usb) ...[
                  TextFormField(
                    controller: _vendorController,
                    decoration: const InputDecoration(labelText: 'Vendor ID'),
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 14.sp),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'ادخل Vendor ID' : null,
                  ),
                  SizedBox(height: 10.h),
                  TextFormField(
                    controller: _productController,
                    decoration: const InputDecoration(labelText: 'Product ID'),
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 14.sp),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'ادخل Product ID' : null,
                  ),
                  SizedBox(height: 12.h),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 40.h),
                    ),
                    onPressed: () {
                      final usbStream = PrinterManager.instance.discovery(
                        type: PrinterType.usb,
                      );
                      late StreamSubscription<PrinterDevice> subscription;
                      subscription = usbStream.listen((p) {
                        setState(() {
                          _nameController.text = p.name;
                          _vendorController.text = p.vendorId ?? '';
                          _productController.text = p.productId ?? '';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم اكتشاف الطابعة: ${p.name}'),
                          ),
                        );
                        subscription.cancel();
                      });
                    },
                    child: Text(
                      'اكتشاف طابعة USB',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 14.sp,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],

                // حقول الشبكة (WiFi)
                if (_selectedType == DevicePrinterType.network) ...[
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'عنوان IP للطابعة',
                    ),
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 14.sp),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'أدخل عنوان IP' : null,
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    'مثال: 192.168.1.100 أو 192.168.0.50',
                    style: AppTextStyles.bodySmall,
                  ),
                  SizedBox(height: 12.h),
                ],

                // الطابعة الافتراضية
                CheckboxListTile(
                  title: Text(
                    'تعيين كطابعة افتراضية',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 14.sp,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  value: _isDefault,
                  onChanged: (val) {
                    if (val != null) setState(() => _isDefault = val);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
      ),
      actionsPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'إلغاء',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 14.sp,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: Size(80.w, 40.h)),
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final printer = MyPrinterDevice(
                id: widget.printer?.id,
                name: _nameController.text,
                type: _selectedType,
                vendorId: _vendorController.text,
                productId: _productController.text,
                address: _addressController.text,
                isDefault: _isDefault,
              );
              final cubit = context.read<PrinterCubit>();
              if (widget.printer == null) {
                await cubit.addPrinter(printer);
              } else {
                await cubit.updatePrinter(printer);
              }
              Navigator.pop(context);
            }
          },
          child: Text(
            'حفظ',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 14.sp,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

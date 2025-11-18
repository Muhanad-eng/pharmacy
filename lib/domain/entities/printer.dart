// lib/domain/entities/printer_entity.dart

import 'package:equatable/equatable.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type_extension.dart';


class MyPrinterDevice extends Equatable {
  final int? id;
  final String name;
  final DevicePrinterType type; // ✅ تغيير إلى DevicePrinterType
  final String? vendorId;
  final String? productId;
  final String? address;
  final int? clinicId;
  final bool isDefault;
  // إضافة الحقل الجديد
  final String? defaultPaperSize; // '58', '80', 'A4'

  const MyPrinterDevice({
    this.id,
    required this.name,
    required this.type,
    this.vendorId,
    this.productId,
    this.address,
    this.clinicId,
    this.isDefault = false,
    this.defaultPaperSize, 
  });

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        vendorId,
        productId,
        address,
        clinicId,
        isDefault,
      ];

  @override
  bool get stringify => true;

  @override
  String toString() {
    return 'MyPrinterDevice('
        'id: $id, '
        'name: "$name", '
        'type: ${type.value}, ' // ✅ الآن سيعمل مع الـ Extension
        'address: ${address ?? "N/A"}, '
        'clinicId: $clinicId, '
        'isDefault: $isDefault'
        ')';
  }
}
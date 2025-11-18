// lib/domain/enums/printer_type_extension.dart
import 'package:flutter/material.dart';
import 'printer_type.dart'; // ✅ استيراد من نفس المجلد

extension DevicePrinterTypeExtension on DevicePrinterType {
  String get value {
    switch (this) {
      case DevicePrinterType.bluetooth: 
        return 'bluetooth';
      case DevicePrinterType.usb: 
        return 'usb';
      case DevicePrinterType.network: 
        return 'network';
      case DevicePrinterType.normal: 
        return 'normal';
    }
  }

  String get displayName {
    switch (this) {
      case DevicePrinterType.bluetooth: 
        return 'بلوتوث';
      case DevicePrinterType.usb: 
        return 'USB';
      case DevicePrinterType.network: 
        return 'واي فاي';
      case DevicePrinterType.normal: 
        return 'عادية';
    }
  }

  IconData get icon {
    switch (this) {
      case DevicePrinterType.bluetooth: // ✅ تصحيح إلى DevicePrinterType
        return Icons.bluetooth;
      case DevicePrinterType.usb: // ✅ تصحيح إلى DevicePrinterType
        return Icons.usb;
      case DevicePrinterType.network: // ✅ تصحيح إلى DevicePrinterType
        return Icons.wifi;
      case DevicePrinterType.normal: // ✅ تصحيح إلى DevicePrinterType
        return Icons.print;
    }
  }

  Color get color {
    switch (this) {
      case DevicePrinterType.bluetooth: // ✅ تصحيح إلى DevicePrinterType
        return Colors.blue;
      case DevicePrinterType.usb: // ✅ تصحيح إلى DevicePrinterType
        return Colors.green;
      case DevicePrinterType.network: // ✅ تصحيح إلى DevicePrinterType
        return Colors.orange;
      case DevicePrinterType.normal: // ✅ تصحيح إلى DevicePrinterType
        return Colors.purple;
    }
  }

  static DevicePrinterType fromString(String value) { // ✅ تصحيح نوع الإرجاع
    final normalizedValue = value.toLowerCase().trim();

    switch (normalizedValue) {
      case 'bluetooth':
      case 'deviceprintertype.bluetooth': // ✅ تصحيح الاسم
      case 'بلوتوث':
        return DevicePrinterType.bluetooth;
      case 'usb':
      case 'deviceprintertype.usb': // ✅ تصحيح الاسم
        return DevicePrinterType.usb;
      case 'network':
      case 'deviceprintertype.network': // ✅ تصحيح الاسم
      case 'wifi':
      case 'deviceprintertype.wifi': // ✅ تصحيح الاسم
      case 'واي فاي':
        return DevicePrinterType.network;
      case 'normal':
      case 'deviceprintertype.normal': // ✅ تصحيح الاسم
      case 'عادية':
        return DevicePrinterType.normal;
      default:
        print('⚠️ نوع طابعة غير معروف: $value, تم استخدام النوع العادي');
        return DevicePrinterType.normal;
    }
  }
}
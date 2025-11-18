import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pos_printer_platform_image_3/flutter_pos_printer_platform_image_3.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:image/image.dart' as imglib;
import 'package:path_provider/path_provider.dart';
import 'package:pharmacy_app_new/core/utils/app_snackbar.dart';
import 'package:pharmacy_app_new/core/utils/arabic_print_utils.dart';
import 'package:pharmacy_app_new/core/utils/device_utils.dart';
import 'package:pharmacy_app_new/core/utils/print_utils.dart';
import 'package:pharmacy_app_new/core/utils/text_sanitizer.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/domain/entities/printer.dart';

import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';


enum MyPrinterType { bluetooth, usb, network }

class PrinterService {
  PrinterService._();
  static final PrinterService instance = PrinterService._();

  final PrinterManager _printerManager = PrinterManager.instance;
  bool _isTablet = false;

  void setAsTablet(bool isTablet) {
    _isTablet = isTablet;
  }

  void autoDetectDeviceType(BuildContext context) {
    _isTablet = DeviceUtils.isTablet(context);
    print(DeviceUtils.getDeviceInfo(context));
  }

  MyPrinterType _convertType(DevicePrinterType type) {
    switch (type) {
      case DevicePrinterType.bluetooth:
        return MyPrinterType.bluetooth;
      case DevicePrinterType.usb:
        return MyPrinterType.usb;
      case DevicePrinterType.network:
        return MyPrinterType.network;
      default:
        return MyPrinterType.usb;
    }
  }

  Future<void> printVisit({
    required BuildContext context,
    
    required Medicine medicine,
    required MyPrinterDevice printer,
    required String printType,
   
  }) async {
    try {
      final lines = ArabicPrintUtils.prepareVisitLines(
       
        medicine: medicine, 
      );

      final sanitized = TextSanitizer.cleanAll(lines);

      await printDocument(
        context: context,
        device: printer,
        lines: sanitized,
        printType: printType,
        showPreview: false,
      );
    } catch (e) {
      _handlePrintError(context, e);
    }
  }

  Future<void> printDocument({
    required BuildContext context,
    required MyPrinterDevice device,
    required List<String> lines,
    required String printType,
    bool showPreview = false,
  }) async {
    try {
      final sanitized = TextSanitizer.cleanAll(lines);

      if (printType == 'A4') {
        await _printA4Document(sanitized);
      } else {
        await _printThermalDocumentEnhanced(context, device, sanitized, printType);
      }
    } catch (e) {
      _handlePrintError(context, e);
    }
  }

  Future<void> _printA4Document(List<String> lines) async {
    final pdfBytes = await PrintUtils.generatePdfBytes(lines);
    await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
  }

  Future<void> _printThermalDocumentEnhanced(
    BuildContext context,
    MyPrinterDevice device,
    List<String> lines,
    String? printType,
  ) async {
    final paperSize = _getPaperSize(printType);

    if (_isTablet) {
      await _printViaRawBTWithCutSpace(lines);
    } else {
      final bytes = await _generateArabicEscPosBytes(lines, paperSize);
      await _printViaDirectConnection(device, bytes);
    }
  }

  Future<List<int>> _generateArabicEscPosBytes(
    List<String> lines, PaperSize paperSize) async {
  final generator = Generator(paperSize, await CapabilityProfile.load());
  List<int> bytes = [];

  bytes += generator.reset();
  // استخدم UTF-8 لتدعم العربية بدلاً من CP864
  bytes += generator.setGlobalCodeTable('CP1256'); 
  bytes += generator.feed(1);

  for (String line in lines) {
    // تنظيف النصوص مع الحفاظ على الحروف العربية
    line = TextSanitizer.clean(line)
        .replaceAll('–', '-') // استبدال الشرطة الطويلة
        .replaceAll('—', '-'); // استبدال الشرطة المائلة الطويلة

    if (line.contains('===')) {
      bytes += generator.text(
        '-' * (paperSize == PaperSize.mm58 ? 32 : 48),
        styles: const PosStyles(align: PosAlign.center),
      );
    } else if (line.trim().isEmpty) {
      bytes += generator.feed(1);
    } else if (line.startsWith('**') && line.endsWith('**')) {
      bytes += generator.text(
        line.replaceAll('**', ''),
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
      );
    } else if (line.startsWith('*') && line.endsWith('*')) {
      bytes += generator.text(
        line.replaceAll('*', ''),
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
    } else {
      bytes += generator.text(
        line,
        styles: const PosStyles(align: PosAlign.right),
      );
    }

    bytes += generator.feed(1);
  }

  bytes += generator.feed(2);
  bytes += _getCutCommand();

  return bytes;
}

  List<int> _getCutCommand() => [0x1D, 0x56, 0x41, 0x00];

  Future<void> _printViaRawBTWithCutSpace(List<String> lines) async {
    try {
      final sanitized = TextSanitizer.cleanAll(lines);

      final linesWithCutSpace = List<String>.from(sanitized)
        ..addAll(List.filled(4, '')); // إضافة عدة أسطر للقص اليدوي

      final imageBytes = await PrintUtils.generatePreviewImage(linesWithCutSpace);
      final imglib.Image? decodedImage = imglib.decodeImage(imageBytes);
      if (decodedImage == null) throw Exception('فشل في فك تشفير الصورة');

      final pngBytes = Uint8List.fromList(imglib.encodePng(decodedImage));
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/print_arabic_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles([XFile(filePath, mimeType: 'image/png')], text: 'RawBT');

      Future.delayed(const Duration(minutes: 2), () {
        if (file.existsSync()) file.deleteSync();
      });
    } catch (e) {
      throw Exception('فشل في الطباعة: $e');
    }
  }

  Future<void> _printViaDirectConnection(MyPrinterDevice device, List<int> bytes) async {
    late PrinterType type;
    late BasePrinterInput model;

    switch (_convertType(device.type)) {
      case MyPrinterType.usb:
        type = PrinterType.usb;
        model = UsbPrinterInput(
          name: device.name,
          vendorId: device.vendorId ?? '0',
          productId: device.productId ?? '0',
        );
        break;
      case MyPrinterType.bluetooth:
        type = PrinterType.bluetooth;
        model = BluetoothPrinterInput(
          name: device.name,
          address: device.address ?? '',
          isBle: false,
          autoConnect: true,
        );
        break;
      case MyPrinterType.network:
        type = PrinterType.tcp;
        model = TcpPrinterInput(ipAddress: device.address ?? '');
        break;
    }

    try {
      await _printerManager.connect(type: type, model: model);
      await _printerManager.send(type: type, bytes: bytes).timeout(const Duration(seconds: 15));
    } finally {
      await _printerManager.disconnect(type: type);
    }
  }

  void _handlePrintError(BuildContext context, dynamic error) {
    final errorString = error.toString();

    if (errorString.contains('trial') ||
        errorString.contains('demo') ||
        errorString.contains('Trial') ||
        errorString.contains('تجريبية')) {
      print('⚠️ تم تجاهل رسالة النسخة التجريبية');
      return;
    }

    print('❌ خطأ في الطباعة: $error');
    AppSnackBar.error(context, '⚠️ فشل في الطباعة: $error');

    if (errorString.contains('connect') || errorString.contains('USB')) {
      _showRawBTGuide(context, error);
    }
  }

  void _showRawBTGuide(BuildContext context, dynamic error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🖨️ مشكلة في الاتصال'),
        content: const Text(
          'فشل الاتصال المباشر بالطابعة\n\n'
          'الحلول المقترحة:\n'
          '• تأكد من توصيل الطابعة\n'
          '• جرب استخدام تطبيق RawBT\n',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('حاول مرة أخرى'),
          ),
        ],
      ),
    );
  }

  PaperSize _getPaperSize(String? printType) {
    final typeToUse = printType ?? '58';
    switch (typeToUse) {
      case '58':
        return PaperSize.mm58;
      case '80':
        return PaperSize.mm80;
      default:
        return PaperSize.mm58;
    }
  }

  Future<void> testPrint({
    required BuildContext context,
    required MyPrinterDevice device,
  }) async {
    try {
      final testLines = ArabicPrintUtils.prepareTestLines(device);
      final sanitized = TextSanitizer.cleanAll(testLines);

      await printDocument(
        context: context,
        device: device,
        lines: sanitized,
        printType: '58',
        showPreview: false,
      );
    } catch (e) {
      AppSnackBar.error(context, '❌ فشل اختبار الطباعة: $e');
    }
  }
}

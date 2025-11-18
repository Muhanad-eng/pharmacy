import 'package:barcode/barcode.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'dart:math';

class BarcodeService {
  /// توليد رقم باركود فريد مكون من [length] خانة (أرقام فقط)
  static String generateUniqueBarcode({int length = 10}) {
    final random = Random();
    String code = '';
    for (int i = 0; i < length; i++) {
      code += random.nextInt(10).toString(); // رقم من 0 إلى 9
    }
    return code;
  }

  /// توليد صورة باركود بصيغة SVG
  static Uint8List generateBarcodeImage(String code,
      {double width = 300, double height = 100}) {
    final bc = Barcode.code128(); // يمكنك استخدام أنواع أخرى مثل EAN13
    final svg = bc.toSvg(
      code,
      width: width,
      height: height,
      fontHeight: 0, // إزالة النص أسفل الباركود
    );

    // تحويل الـ SVG إلى Uint8List للعرض أو الطباعة
    return Uint8List.fromList(utf8.encode(svg));
  }

  /// توليد صورة باركود بصيغة SVG كـ String (للعرض في الويب)
  static String generateBarcodeSvgString(String code,
      {double width = 300, double height = 100}) {
    final bc = Barcode.code128();
    return bc.toSvg(
      code,
      width: width,
      height: height,
      fontHeight: 0,
    );
  }

  /// توليد باركود بصيغة Code39 (بديل)
  static Uint8List generateCode39Barcode(String code,
      {double width = 300, double height = 100}) {
    final bc = Barcode.code39();
    final svg = bc.toSvg(
      code,
      width: width,
      height: height,
      fontHeight: 0,
    );
    return Uint8List.fromList(utf8.encode(svg));
  }

  /// توليد باركود بصيغة EAN13 (للمنتجات التجارية)
  static Uint8List generateEAN13Barcode(String code,
      {double width = 300, double height = 100}) {
    try {
      final bc = Barcode.ean13();
      final svg = bc.toSvg(
        code,
        width: width,
        height: height,
        fontHeight: 0,
      );
      return Uint8List.fromList(utf8.encode(svg));
    } catch (e) {
      // إذا فشل EAN13 نعود لـ Code128
      return generateBarcodeImage(code, width: width, height: height);
    }
  }

  /// التحقق من صحة الباركود (أرقام فقط)
  static bool isValidBarcode(String barcode) {
    if (barcode.isEmpty) return false;
    return RegExp(r'^[0-9]+$').hasMatch(barcode);
  }

  /// توليد باركود مع التحقق من التكرار
  static String generateUniqueBarcodeWithCheck(List<String> existingBarcodes, 
      {int length = 10, int maxAttempts = 100}) {
    for (int i = 0; i < maxAttempts; i++) {
      String newBarcode = generateUniqueBarcode(length: length);
      if (!existingBarcodes.contains(newBarcode)) {
        return newBarcode;
      }
    }
    throw Exception('فشل في توليد باركود فريد بعد $maxAttempts محاولة');
  }
}
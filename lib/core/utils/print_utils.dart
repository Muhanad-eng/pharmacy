// lib/core/utils/print_utils.dart
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:image/image.dart' as imglib;
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;

/// أدوات مساعدة لتحويل البيانات للطباعة
class PrintUtils {
  /// توليد صورة معاينة الطباعة (مفيدة للعربية)
  static Future<Uint8List> generatePreviewImage(
    List<String> lines, {
    bool bold = true,
  }) async {
    const double lineHeight = 30;
    const double fontSize = 24;
    const double width = 400;
    final double height = lines.length * lineHeight + 40;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), paint);

    for (int i = 0; i < lines.length; i++) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: lines[i],
          style: TextStyle(
            color: Colors.black,
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        textDirection: ui.TextDirection.rtl,
      );
      textPainter.layout(maxWidth: width);
      textPainter.paint(canvas, Offset(10, i * lineHeight + 10));
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// إنشاء أوامر ESC/POS للطابعة الحرارية باستخدام الصورة (أفضل للعربية)
  static Future<List<int>> generateEscPosBytes({
    required List<String> lines,
    required PaperSize paperSize,
    PosAlign align = PosAlign.center,
    bool bold = true,
  }) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(paperSize, profile);
    final List<int> bytes = [];

    final previewBytes = await generatePreviewImage(lines, bold: bold);
    final image = imglib.decodePng(previewBytes)!;
    bytes.addAll(generator.imageRaster(image, align: align));

    bytes.addAll(generator.feed(1));
    bytes.addAll(generator.cut());
    return bytes;
  }

  /// إنشاء PDF للطباعة A4 مع دعم الخط العربي
  static Future<Uint8List> generatePdfBytes(List<String> lines) async {
    final pdf = pw.Document();

    // تحميل خط عربي من مجلد assets/fonts/
    final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
    final ttf = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: lines
                .map((line) => pw.Text(
                      line,
                      style: pw.TextStyle(font: ttf, fontSize: 14),
                    ))
                .toList(),
          ),
        ),
      ),
    );
    return pdf.save();
  }

  /// تحديد حجم الورق
  static PaperSize getPaperSize(String printType) {
    switch (printType) {
      case '80':
        return PaperSize.mm80;
      case '58':
      default:
        return PaperSize.mm58;
    }
  }

  /// أوامر ESC/POS نصية محسّنة للعربية (تجريبية)
  static Future<List<int>> generateEscPosBytesEnhanced({
    required List<String> lines,
    required PaperSize paperSize,
    PosAlign align = PosAlign.center,
    bool bold = true,
  }) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(paperSize, profile);
    final List<int> bytes = [];

    bytes.addAll(generator.reset());
    //bytes.addAll(generator.setGlobalCodeTable('16')); // CP864

    for (final line in lines) {
      // عكس النص لأن ESC/POS لا يدعم RTL
      final reversedLine = line.split('').reversed.join();
      bytes.addAll(generator.text(
        reversedLine,
        styles: PosStyles(
          align: align,
          bold: bold,
          fontType: PosFontType.fontA,
        ),
      ));
      bytes.addAll(generator.feed(1));
    }

    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut(mode: PosCutMode.full));
    return bytes;
  }
}

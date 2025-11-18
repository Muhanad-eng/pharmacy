import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

/// كائن يمثل عملية بيع لمنتج واحد
class PrintableTransaction {
  final String productName;
  final int quantity;
  final double price;

  PrintableTransaction({
    required this.productName,
    required this.quantity,
    required this.price,
  });

  double get total => quantity * price;
}

/// مساعد لإنشاء وطباعة ومشاركة ملفات PDF
class PDFHelper {

  /// إنشاء فاتورة PDF يومية
  static Future<pw.Document> generateDailySalesPdf({
    required String storeName,
    required List<PrintableTransaction> sales,
    int invoiceNumber = 1,
  }) async {
    final pdf = pw.Document();
    final today = DateTime.now();
    final total = sales.fold<double>(0, (sum, item) => sum + item.total);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(storeName, style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold)),
                    pw.Text('فاتورة مبيعات رقم: $invoiceNumber', style: const pw.TextStyle(fontSize: 14)),
                    pw.Text('التاريخ: ${today.year}-${today.month}-${today.day}', style: const pw.TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                border: pw.TableBorder.all(),
                headers: ['المنتج', 'الكمية', 'السعر', 'الإجمالي'],
                data: sales.map((t) => [t.productName, t.quantity.toString(), t.price.toStringAsFixed(2), t.total.toStringAsFixed(2)]).toList(),
              ),
              pw.SizedBox(height: 16),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text('الإجمالي الكلي: ${total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 24),
              pw.Center(
                child: pw.Text('شكراً لتعاملكم معنا!', style: pw.TextStyle(fontSize: 14, fontStyle: pw.FontStyle.italic)),
              ),
            ],
          );
        },
      ),
    );
    return pdf;
  }

  /// طباعة PDF
  static Future<void> printPdf(pw.Document pdf) async {
    try {
      await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    } catch (e) {
      print("خطأ أثناء الطباعة: $e");
    }
  }

  /// حفظ PDF على الجهاز مع اختيار مجلد
  static Future<String?> savePdfWithPicker(pw.Document pdf, {String? fileName}) async {
    final selectedDirectory = await FilePicker.platform.getDirectoryPath(dialogTitle: "اختر مجلد لحفظ PDF");
    if (selectedDirectory == null) return null;

    final name = fileName ?? "فاتورة_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf";
    final fullPath = "$selectedDirectory/$name";

    try {
      await File(fullPath).writeAsBytes(await pdf.save());
    } catch (e) {
      print("خطأ أثناء حفظ PDF: $e");
      return null;
    }

    return fullPath;
  }

  /// مشاركة PDF عبر واتساب أو أي تطبيق مشاركة
  static Future<void> sharePdf(String filePath) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath)],
          text: "📄 مشاركة ملف PDF",
        ),
      );
    } catch (e) {
      print("خطأ أثناء مشاركة PDF: $e");
    }
  }
}

import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import '../../data/models/dispense_record_model.dart';

/// تصدير تقارير صرف الأدوية إلى Excel أو PDF ومشاركتها
class ReportExporter {

  /// تصدير بيانات التقرير إلى Excel
  static Future<String?> exportToExcel({
    required List<DispenseRecordModel> records,
    Map<int, String>? medicineNames,
    String? fileName,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Report'];

    // إضافة رؤوس الأعمدة
    sheet.appendRow([
      TextCellValue('الدواء'),
      TextCellValue('الكمية المصروفة'),
  
    ]);

    double totalAmount = 0;

    // إضافة البيانات
    for (var r in records) {
      final name = medicineNames?[r.medicineId] ?? 'غير معروف';

     
      sheet.appendRow([
        TextCellValue(name),
        IntCellValue(r.quantity),
        
      ]);
    }

    final bytes = excel.encode();
    if (bytes == null) throw Exception("فشل إنشاء ملف Excel");

    String? selectedDirectory = await FilePicker.platform.getDirectoryPath(
      dialogTitle: "اختر مجلد لحفظ ملف Excel",
    );
    if (selectedDirectory == null) return null;

    final name = fileName ?? "تقرير_صرف.xlsx";
    final file = File('$selectedDirectory/$name');

    try {
      await file.writeAsBytes(bytes, flush: true);
    } catch (e) {
      print("خطأ أثناء حفظ Excel: $e");
      return null;
    }

    return file.path;
  }

  /// تصدير بيانات التقرير إلى PDF
  static Future<String?> exportToPDF({
    required List<DispenseRecordModel> records,
    Map<int, String>? medicineNames,
    Map<int, double>? medicinePrices,
    String? fileName,
  }) async {
    final pdf = pw.Document();

    double totalAmount = 0;
    final dataRows = records.map((r) {
      final name = medicineNames?[r.medicineId] ?? 'غير معروف';
      final price = medicinePrices?[r.medicineId] ?? 0;
      final total = price * r.quantity;
      totalAmount += total;
      return [
        name,
        r.quantity.toString(),
        price.toStringAsFixed(2),
        total.toStringAsFixed(2),
      ];
    }).toList();

    dataRows.add(['الإجمالي الكلي', '', '', totalAmount.toStringAsFixed(2)]);

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('تقرير صرف الأدوية',
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: ['الدواء', 'الكمية المصروفة', 'السعر', 'الإجمالي'],
                data: dataRows,
                headerStyle:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
                cellStyle: pw.TextStyle(fontSize: 12),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            ],
          );
        },
      ),
    );

    String? selectedDirectory = await FilePicker.platform.getDirectoryPath(
        dialogTitle: "اختر مجلد لحفظ ملف PDF");
    if (selectedDirectory == null) return null;

    final name = fileName ?? "تقرير_صرف.pdf";
    final file = File('$selectedDirectory/$name');

    try {
      await file.writeAsBytes(await pdf.save());
    } catch (e) {
      print("خطأ أثناء حفظ PDF: $e");
      return null;
    }

    return file.path;
  }

  /// مشاركة ملف Excel
  static Future<void> shareExcel(String filePath) async {
    try {
      await Share.shareXFiles([XFile(filePath)],
          text: "📊 مشاركة تقرير Excel");
    } catch (e) {
      print("خطأ أثناء مشاركة Excel: $e");
    }
  }

  /// مشاركة ملف PDF
  static Future<void> shareReportPdf(String filePath) async {
    try {
      await Share.shareXFiles([XFile(filePath)],
          text: "📄 مشاركة تقرير PDF");
    } catch (e) {
      print("خطأ أثناء مشاركة PDF: $e");
    }
  }
}

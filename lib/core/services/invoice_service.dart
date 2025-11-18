import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/entities/medicine.dart';

/// خدمة لإنشاء وحفظ وطباعة ومشاركة فواتير صرف الأدوية
class DispenseInvoiceService {

  // ✅ تحميل خط عربي من assets
  static Future<pw.Font> _loadArabicFont() async {
    try {
      // تأكد من وجود الخط في مجلد assets/fonts في مشروعك
      final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
      final font = pw.Font.ttf(fontData);
      return font;
    } catch (e) {
      print('⚠️ لم يتم تحميل الخط العربي، استخدام بديل: $e');
      return _getFallbackFont();
    }
  }

  // ✅ خط بديل للعربية - استخدام الخطوط المدمجة
  static pw.Font _getFallbackFont() {
    // استخدام خط بسيط يدعم Unicode
    return pw.Font.courier();
  }

  // ✅ بديل لـ rootBundle إذا لم يكن متوفراً
  static Future<pw.Font> _loadArabicFontAlternative() async {
    try {
      // طريقة بديلة لتحميل الخط من ملف في التخزين الداخلي
      final file = File('assets/fonts/arabic_font.ttf');
      if (await file.exists()) {
        final fontData = await file.readAsBytes();
        return pw.Font.ttf(fontData.buffer.asByteData());
      }
      throw Exception('الخط غير موجود');
    } catch (e) {
      print('❌ فشل تحميل الخط البديل: $e');
      return _getFallbackFont();
    }
  }

  /// إنشاء فاتورة PDF للوصفة الطبية مع دعم العربية
  static Future<String?> generateAndSaveInvoicePDF({
    required List<Medicine> medicines,
    required String pharmacyName,
   
    bool showPrintDialog = true,
  }) async {
    final pdf = pw.Document();
    
    // ✅ استخدام الخط العربي أو الخط البديل
    pw.Font arabicFont;
    try {
      arabicFont = await _loadArabicFont();
    } catch (e) {
      print('⚠️ استخدام الخط البديل: $e');
      arabicFont = _getFallbackFont();
    }
    
    String today = DateFormat('yyyy-MM-dd – HH:mm').format(DateTime.now());

    // حساب الإجمالي
    int totalItems = medicines.fold<int>(0, (sum, med) => sum + med.quantity);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl, // ✅ مهم للغة العربية
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(24),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // ✅ رأس الوصفة
                  pw.Center(
                    child: pw.Column(
                      children: [
                        pw.Text(pharmacyName, 
                            style: pw.TextStyle(
                              fontSize: 24, 
                              fontWeight: pw.FontWeight.bold,
                              font: arabicFont,
                            )),
                        pw.SizedBox(height: 8),
                        pw.Text('الوصفة الطبية', 
                            style: pw.TextStyle(
                              fontSize: 18, 
                              fontWeight: pw.FontWeight.bold,
                              font: arabicFont,
                            )),
                      ],
                    ),
                  ),
                  
                  pw.SizedBox(height: 20),
                  
                  // ✅ معلومات الوصفة
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                   
                      pw.Text('التاريخ: $today', 
                          style: pw.TextStyle(font: arabicFont)),
                    ],
                  ),
                  
                  pw.SizedBox(height: 20),
                  pw.Divider(),
                  
                  // ✅ قائمة الأدوية
                  pw.Text('الأدوية الموصوفة:', 
                      style: pw.TextStyle(
                        fontSize: 16, 
                        fontWeight: pw.FontWeight.bold,
                        font: arabicFont,
                      )),
                  
                  pw.SizedBox(height: 10),
                  
                  // ✅ جدول الأدوية
                  pw.Table(
                    border: pw.TableBorder.all(),
                    children: [
                      // رأس الجدول
                      pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('اسم الدواء', 
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  font: arabicFont,
                                ),
                                textAlign: pw.TextAlign.center),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('الشكل/التركيز', 
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  font: arabicFont,
                                ),
                                textAlign: pw.TextAlign.center),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text('الكمية', 
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  font: arabicFont,
                                ),
                                textAlign: pw.TextAlign.center),
                          ),
                        ],
                      ),
                      // بيانات الأدوية
                      for (var medicine in medicines)
                        pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(medicine.name, 
                                  style: pw.TextStyle(font: arabicFont),
                                  textAlign: pw.TextAlign.center),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text('${medicine.form} - ${medicine.strength}', 
                                  style: pw.TextStyle(font: arabicFont),
                                  textAlign: pw.TextAlign.center),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(medicine.quantity.toString(), 
                                  style: pw.TextStyle(font: arabicFont),
                                  textAlign: pw.TextAlign.center),
                            ),
                          ],
                        ),
                    ],
                  ),
                  
                  pw.SizedBox(height: 20),
                  
                  // ✅ الإجمالي
                  pw.Align(
                    alignment: pw.Alignment.centerLeft,
                    child: pw.Text('إجمالي العناصر: $totalItems',
                        style: pw.TextStyle(
                          fontSize: 14, 
                          fontWeight: pw.FontWeight.bold,
                          font: arabicFont,
                        )),
                  ),
                  
                  pw.SizedBox(height: 30),
                  
                  // ✅ تذييل الوصفة
                  pw.Center(
                    child: pw.Column(
                      children: [
                        pw.Text('شكراً لثقتكم بنا', 
                            style: pw.TextStyle(
                              fontSize: 12, 
                              fontStyle: pw.FontStyle.italic,
                              font: arabicFont,
                            )),
                        pw.SizedBox(height: 4),
                        pw.Text('نتمنى لكم الشفاء العاجل', 
                            style: pw.TextStyle(
                              fontSize: 12, 
                              fontStyle: pw.FontStyle.italic,
                              font: arabicFont,
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    // ✅ حفظ الملف
    try {
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath(
        dialogTitle: "اختر مجلد لحفظ الوصفة"
      );
      
      if (selectedDirectory == null) return null;

      String fileName = "وصفة_طبية_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf";
      String fullPath = "$selectedDirectory/$fileName";

      final file = File(fullPath);
      await file.writeAsBytes(await pdf.save());
      
      // ✅ الطباعة إذا طلب المستخدم
      if (showPrintDialog) {
        await Printing.layoutPdf(onLayout: (format) async => pdf.save());
      }

      return fullPath;
      
    } catch (e) {
      print("❌ خطأ أثناء حفظ/طباعة الوصفة: $e");
      return null;
    }
  }

  /// ✅ مشاركة الوصفة الطبية
  static Future<void> sharePrescription(String filePath) async {
    try {
      await Share.shareXFiles(
        [XFile(filePath)],
        text: "📄 الوصفة الطبية",
      );
    } catch (e) {
      print("❌ خطأ أثناء مشاركة الوصفة: $e");
    }
  }

  /// ✅ طباعة مباشرة بدون حفظ
  static Future<void> printPrescriptionDirectly({
    required List<Medicine> medicines,
    required String pharmacyName,
    String? patientName,
    String? doctorName,
  }) async {
    final pdf = pw.Document();
    
    // ✅ استخدام الخط العربي أو الخط البديل
    pw.Font arabicFont;
    try {
      arabicFont = await _loadArabicFont();
    } catch (e) {
      print('⚠️ استخدام الخط البديل: $e');
      arabicFont = _getFallbackFont();
    }
    
    String today = DateFormat('yyyy-MM-dd – HH:mm').format(DateTime.now());
    int totalItems = medicines.fold<int>(0, (sum, med) => sum + med.quantity);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl, // ✅ مهم للغة العربية
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(24),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Center(
                    child: pw.Text(pharmacyName, 
                        style: pw.TextStyle(
                          fontSize: 20, 
                          fontWeight: pw.FontWeight.bold,
                          font: arabicFont,
                        )),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Center(
                    child: pw.Text('الوصفة الطبية', 
                        style: pw.TextStyle(
                          fontSize: 16, 
                          fontWeight: pw.FontWeight.bold,
                          font: arabicFont,
                        )),
                  ),
                  pw.SizedBox(height: 15),
                  
                  // معلومات سريعة
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      if (patientName != null) 
                        pw.Text('المريض: $patientName', 
                            style: pw.TextStyle(font: arabicFont)),
                      pw.Text('التاريخ: $today', 
                          style: pw.TextStyle(font: arabicFont)),
                    ],
                  ),
                  
                  pw.SizedBox(height: 15),
                  pw.Divider(),
                  
                  // قائمة الأدوية المبسطة
                  for (var medicine in medicines)
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 4),
                      child: pw.Row(
                        children: [
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(medicine.name, 
                                style: pw.TextStyle(font: arabicFont)),
                          ),
                          pw.Expanded(
                            child: pw.Text('${medicine.form} - ${medicine.strength}', 
                                style: pw.TextStyle(font: arabicFont)),
                          ),
                          pw.Text('${medicine.quantity}x', 
                              style: pw.TextStyle(font: arabicFont)),
                        ],
                      ),
                    ),
                  
                  pw.SizedBox(height: 15),
                  pw.Divider(),
                  pw.Text('الإجمالي: $totalItems عنصر', 
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        font: arabicFont,
                      )),
                ],
              ),
            ),
          );
        },
      ),
    );

    try {
      await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    } catch (e) {
      print("❌ خطأ أثناء الطباعة: $e");
    }
  }
}


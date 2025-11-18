import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pharmacy_app_new/core/services/invoice_service.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/core/utils/app_snackbar.dart';

class PrescriptionScreen extends StatelessWidget {
  final List<Medicine> medicines;
  final String pharmacyName;

  const PrescriptionScreen({Key? key, required this.medicines, required this.pharmacyName})
    : super(key: key);

  int get _totalItems {
    return medicines.fold<int>(
      0,
      (sum, med) => sum + med.quantity,
    ); // ✅ إضافة <int>
  }

  void _savePrescription(BuildContext context) async {
    try {
      // ✅ استخدام الخدمة الجديدة المعدلة
      final result = await DispenseInvoiceService.generateAndSaveInvoicePDF(
        medicines: medicines, // ✅ تمرير List<Medicine> مباشرة

        showPrintDialog: true,
        pharmacyName: 'مركز الامين',
      );

      if (result != null) {
        AppSnackBar.success(context, "✅ تم حفظ الوصفة في: $result");
      } else {
        AppSnackBar.warning(context, "تم إلغاء حفظ الوصفة");
      }
    } catch (e) {
      AppSnackBar.error(context, "فشل حفظ الوصفة: $e");
    }
  }

  void _sharePrescription(BuildContext context) async {
    try {
      // ✅ استخدام الخدمة الجديدة للمشاركة
      final result = await DispenseInvoiceService.generateAndSaveInvoicePDF(
        medicines: medicines,
        pharmacyName: "مركز الامين",

        showPrintDialog: false, // ✅ لا تعرض نافذة الطباعة
      );

      if (result != null) {
        await DispenseInvoiceService.sharePrescription(result);
        AppSnackBar.success(context, "✅ تم مشاركة الوصفة");
      }
    } catch (e) {
      AppSnackBar.error(context, "فشل مشاركة الوصفة: $e");
    }
  }

  void _printPrescription(BuildContext context) async {
    try {
      // ✅ استخدام الخدمة الجديدة للطباعة المباشرة
      await DispenseInvoiceService.printPrescriptionDirectly(
        medicines: medicines,
        pharmacyName: pharmacyName,
      
      );
      AppSnackBar.success(context, "✅ تم إرسال الوصفة للطباعة");
    } catch (e) {
      AppSnackBar.error(context, "فشل طباعة الوصفة: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (medicines.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("الوصفة الطبية"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.medication_outlined,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 20),
              const Text(
                "لا توجد أدوية في الوصفة",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 10),
              const Text(
                "يرجى إضافة أدوية لإنشاء وصفة",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text("العودة لاختيار الأدوية"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("الوصفة الطبية"),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'save':
                  _savePrescription(context);
                  break;
                case 'share':
                  _sharePrescription(context);
                  break;
                case 'print':
                  _printPrescription(context);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'save',
                child: Row(
                  children: [
                    Icon(Icons.save, size: 20),
                    SizedBox(width: 8),
                    Text("حفظ كـ PDF"),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 8),
                    Text("مشاركة"),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'print',
                child: Row(
                  children: [
                    Icon(Icons.print, size: 20),
                    SizedBox(width: 8),
                    Text("طباعة مباشرة"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ✅ رأس الوصفة
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[100]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                 "مركز الامين",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
               

                Text(
                  "التاريخ: ${DateFormat('yyyy-MM-dd – HH:mm').format(DateTime.now())}",
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text("عدد الأدوية: ${medicines.length}")],
                ),
              ],
            ),
          ),

          // ✅ قائمة الأدوية
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: medicines.length,
              itemBuilder: (context, index) {
                final med = medicines[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.medication,
                        color: Colors.blue[800],
                        size: 24,
                      ),
                    ),
                    title: Text(
                      med.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text("${med.form} - ${med.strength}"),
                        Text(
                          "الكمية: ${med.quantity}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        "${med.quantity}x",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ✅ تذييل الوصفة
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "الإجمالي:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "$_totalItems دواء ",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  "نتمنى لكم الشفاء العاجل",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // ✅ زر الطباعة المباشرة
          FloatingActionButton(
            onPressed: () => _printPrescription(context),
            heroTag: "print_btn",
            tooltip: "طباعة مباشرة",
            child: const Icon(Icons.print),
          ),
          const SizedBox(height: 10),
          // ✅ زر حفظ PDF
          FloatingActionButton.extended(
            onPressed: () => _savePrescription(context),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text("حفظ PDF"),
            tooltip: "حفظ الوصفة كملف PDF",
          ),
        ],
      ),
    );
  }
}

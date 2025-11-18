import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pharmacy_app_new/core/utils/report_export.dart';
import 'package:pharmacy_app_new/core/utils/app_snackbar.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/domain/entities/dispense_record.dart';
import 'package:pharmacy_app_new/data/models/dispense_record_model.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_state.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_state.dart';
import 'package:share_plus/share_plus.dart';

class AdvancedDispenseReportScreen extends StatefulWidget {
  const AdvancedDispenseReportScreen({Key? key}) : super(key: key);

  @override
  State<AdvancedDispenseReportScreen> createState() =>
      _AdvancedDispenseReportScreenState();
}

class _AdvancedDispenseReportScreenState
    extends State<AdvancedDispenseReportScreen> {
  late DateTime _startDate;
  late DateTime _endDate;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = now;
    _loadInitialData();
  }

  void _loadInitialData() async {
    try {
      // ✅ استخدام نفس منطق الصفحات الأخرى
      await context.read<MedicineCubit>().waitForMedicines();
      _loadReport();
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _loadReport() {
    setState(() => _loading = true);
    
    final cubit = context.read<DispenseCubit>();
    final start = DateFormat('yyyy-MM-dd').format(_startDate);
    final end = DateFormat('yyyy-MM-dd').format(_endDate);
    
    print('📊 تحميل تقرير الصرف من $start إلى $end');
    
    cubit.loadDispenses(startDate: start, endDate: end);
    setState(() => _loading = false);
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadReport();
    }
  }

  String _getMedicineName(int medicineId, List<Medicine> medicines) {
    try {
      final medicine = medicines.firstWhere((m) => m.id == medicineId);
      return medicine.name;
    } catch (_) {
      return "دواء غير معروف (ID: $medicineId)";
    }
  }

  Map<int, String> _getMedicineNamesMap(List<Medicine> medicines) {
    return {for (var m in medicines) m.id!: m.name};
  }

  Map<int, double> _getMedicinePricesMap(List<Medicine> medicines) {
    // ✅ يمكنك إضافة أسعار حقيقية هنا لاحقاً
    return {for (var m in medicines) m.id!: 1.0}; // سعر افتراضي
  }

  // ✅ دالة جديدة لتحويل DispenseRecord إلى DispenseRecordModel
  DispenseRecordModel _convertToModel(DispenseRecord record) {
    return DispenseRecordModel(
      id: record.id,
      patientCode: record.patientCode,
      medicineId: record.medicineId,
      quantity: record.quantity,
      dispenseType: record.dispenseType,
      date: record.date,
      
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd');
    final rangeText =
        '${dateFormat.format(_startDate)} - ${dateFormat.format(_endDate)}';

    return Scaffold(
      appBar: AppBar(
        title: Text("تقرير الصرف المتقدم ($rangeText)"),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _pickDateRange,
            tooltip: "تعديل النطاق الزمني",
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: "تصدير PDF",
            onPressed: () async {
              try {
                final medicineState = context.read<MedicineCubit>().state;
                final dispenseState = context.read<DispenseCubit>().state;
                
                if (medicineState is! MedicineLoaded || dispenseState is! DispenseLoaded) {
                  AppSnackBar.error(context, "لم يتم تحميل البيانات بعد");
                  return;
                }

                final medicines = medicineState.medicines;
                final records = dispenseState.records;

                final path = await ReportExporter.exportToPDF(
                  // ✅ استخدام الدالة الجديدة بدلاً من toModel()
                  records: records.map((r) => _convertToModel(r)).toList(),
                  medicineNames: _getMedicineNamesMap(medicines),
                  medicinePrices: _getMedicinePricesMap(medicines),
                );
                
                if (path != null) {
                  AppSnackBar.success(context, "تم حفظ PDF في: $path");
                }
              } catch (e) {
                AppSnackBar.error(context, "خطأ عند تصدير PDF: $e");
              }
            },
          ),
          IconButton(
  icon: const Icon(Icons.grid_on),
  tooltip: "تصدير Excel",
  onPressed: () async {
    try {
      final medicineState = context.read<MedicineCubit>().state;
      final dispenseState = context.read<DispenseCubit>().state;
      
      if (medicineState is! MedicineLoaded || dispenseState is! DispenseLoaded) {
        AppSnackBar.error(context, "لم يتم تحميل البيانات بعد");
        return;
      }

      final medicines = medicineState.medicines;
      final records = dispenseState.records;

      // 1) إنشاء ملف Excel
      final path = await ReportExporter.exportToExcel(
        records: records.map((r) => _convertToModel(r)).toList(),
        medicineNames: _getMedicineNamesMap(medicines),
      );

      if (path != null) {
        // 2) مشاركته عبر واتساب أو أي تطبيق آخر
        await Share.shareXFiles(
          [XFile(path)],
          text: "تقرير الصرف",
        );

        AppSnackBar.success(context, "تم إنشاء الملف ومشاركته");
      }

    } catch (e) {
      AppSnackBar.error(context, "خطأ عند تصدير Excel: $e");
    }
  },
),

        ],
      ),
      body: BlocBuilder<MedicineCubit, MedicineState>(
        builder: (context, medicineState) {
          return BlocBuilder<DispenseCubit, DispenseState>(
            builder: (context, dispenseState) {
          

              if (_loading || 
                  medicineState is MedicineLoading || 
                  dispenseState is DispenseLoading) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text("جاري تحميل التقرير..."),
                    ],
                  ),
                );
              }

              if (medicineState is! MedicineLoaded || dispenseState is! DispenseLoaded) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      const Text(
                        "لم يتم تحميل البيانات",
                        style: TextStyle(fontSize: 16, color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadReport,
                        child: const Text("إعادة تحميل"),
                      ),
                    ],
                  ),
                );
              }

              final medicines = medicineState.medicines;
              final records = dispenseState.records;

              if (records.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bar_chart, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        "لا توجد بيانات صرف في الفترة المحددة",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        rangeText,
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              // ✅ إحصائيات
              final totalItems = records.fold<int>(0, (sum, record) => sum + record.quantity);
              final uniquePatients = records.map((r) => r.patientCode).toSet().length;
              final uniqueMedicines = records.map((r) => r.medicineId).toSet().length;

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // ✅ بطاقة الإحصائيات
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              "إحصائيات التقرير",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatItem("المعاملات", records.length.toString()),
                                _buildStatItem("العناصر", totalItems.toString()),
                                _buildStatItem("المرضى", uniquePatients.toString()),
                                _buildStatItem("الأدوية", uniqueMedicines.toString()),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // ✅ قائمة الصرفيات
                    Expanded(
                      child: ListView.separated(
                        itemCount: records.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final record = records[index];
                          final medicineName = _getMedicineName(record.medicineId, medicines);

                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.medication, color: Colors.blue),
                              title: Text(
                                medicineName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("كود المريض: ${record.patientCode}"),
                                  Text("الكمية المصروفة: ${record.quantity}"),
                                  Text("التاريخ: ${DateFormat('yyyy-MM-dd – HH:mm').format(DateTime.parse(record.date))}"),
                                ],
                              ),
                              trailing: Chip(
                                label: Text(
                                  "${record.quantity}x",
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.blue,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // ✅ الإجمالي
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "إجمالي الكميات المصروفة:",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            totalItems.toString(),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
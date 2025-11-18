import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_state.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_state.dart';

class DispenseRecordsScreen extends StatefulWidget {
  const DispenseRecordsScreen({Key? key}) : super(key: key);

  @override
  State<DispenseRecordsScreen> createState() => _DispenseRecordsScreenState();
}

class _DispenseRecordsScreenState extends State<DispenseRecordsScreen> {
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _endDate = DateTime.now();
    _startDate = _endDate.subtract(const Duration(days: 30));
    _loadInitialData();
  }

  void _loadInitialData() async {
    try {
      // ✅ انتظار تحميل الأدوية أولاً
      await context.read<MedicineCubit>().waitForMedicines();
      _loadDispenses();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _loadDispenses() {
    final cubit = context.read<DispenseCubit>();
    final start = DateFormat('yyyy-MM-dd').format(_startDate);
    final end = DateFormat('yyyy-MM-dd').format(_endDate);
    cubit.loadDispenses(startDate: start, endDate: end);
    setState(() => _isLoading = false);
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null && mounted) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
        _isLoading = true;
      });
      _loadDispenses();
    }
  }

  String _getMedicineName(int medicineId, List<Medicine> medicines) {
    try {
      print('🔍 البحث عن دواء ID: $medicineId');
      print('📊 عدد الأدوية المتاحة: ${medicines.length}');
      
      for (var medicine in medicines.take(5)) {
        print('💊 ${medicine.id}: ${medicine.name}');
      }
      
      final medicine = medicines.firstWhere((m) => m.id == medicineId);
      print('✅ وجد: ${medicine.name}');
      return medicine.name;
    } catch (e) {
      print('❌ لم يتم العثور على دواء ID: $medicineId');
      print('❌ الخطأ: $e');
      return "غير معروف (ID: $medicineId)";
    }
  }

  void _refreshData() async {
    if (mounted) setState(() => _isLoading = true);
    await context.read<MedicineCubit>().loadMedicines();
    _loadDispenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "سجل الصرفيات (${DateFormat('yyyy-MM-dd').format(_startDate)} - ${DateFormat('yyyy-MM-dd').format(_endDate)})",
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            tooltip: "تعديل النطاق الزمني",
            onPressed: _pickDateRange,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "تحديث",
            onPressed: _refreshData,
          ),
        ],
      ),
      body: BlocBuilder<MedicineCubit, MedicineState>(
        builder: (context, medicineState) {
          return BlocBuilder<DispenseCubit, DispenseState>(
            builder: (context, dispenseState) {
              print('💊 حالة الأدوية: ${medicineState.runtimeType}');
              print('📋 حالة الصرف: ${dispenseState.runtimeType}');

              if (_isLoading || 
                  medicineState is MedicineLoading || 
                  dispenseState is DispenseLoading || 
                  dispenseState is DispenseSaving) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text("جاري تحميل البيانات..."),
                    ],
                  ),
                );
              }

              if (medicineState is! MedicineLoaded) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      const Text(
                        "لم يتم تحميل الأدوية بعد",
                        style: TextStyle(fontSize: 16, color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _refreshData,
                        child: const Text("إعادة تحميل"),
                      ),
                    ],
                  ),
                );
              }

              final medicines = medicineState.medicines;
              final records = dispenseState is DispenseLoaded 
                  ? dispenseState.records 
                  : dispenseState is DispenseSuccess 
                      ? dispenseState.records 
                      : [];

              if (records.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        "لا توجد معاملات صرف لهذا النطاق",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${DateFormat('yyyy-MM-dd').format(_startDate)} - ${DateFormat('yyyy-MM-dd').format(_endDate)}",
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              // ✅ إصلاح نوع البيانات هنا
              final totalItems = records.fold<int>(0, (sum, record) => sum + (record.quantity as int));
              final uniquePatients = records.map((r) => r.patientCode).toSet().length;

              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue[100]!),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem("المعاملات", records.length.toString()),
                        _buildStatItem("العناصر", totalItems.toString()),
                        _buildStatItem("المرضى", uniquePatients.toString()),
                      ],
                    ),
                  ),
                  
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: records.length,
                      itemBuilder: (context, index) {
                        final record = records[index];
                        final medicineName = _getMedicineName(record.medicineId, medicines);

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: const Icon(Icons.medication, color: Colors.blue),
                            title: Text(
                              medicineName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("المريض: ${record.patientCode}"),
                                Text("الكمية: ${record.quantity}"),
                                Text("التاريخ: ${DateFormat('yyyy-MM-dd').format(DateTime.parse(record.date))}"),
                              ],
                            ),
                            trailing: Chip(
                              label: Text("${record.quantity}x"),
                              backgroundColor: Colors.blue,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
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
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }
}
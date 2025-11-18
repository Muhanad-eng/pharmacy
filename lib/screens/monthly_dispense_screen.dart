import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_state.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_state.dart';

class MonthlyDispenseScreen extends StatefulWidget {
  const MonthlyDispenseScreen({Key? key}) : super(key: key);

  @override
  State<MonthlyDispenseScreen> createState() => _MonthlyDispenseScreenState();
}

class _MonthlyDispenseScreenState extends State<MonthlyDispenseScreen> {
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _resetToLast30Days();
    _loadInitialData();
  }

  // -----------------------------
  // 1) إعداد الفترات الزمنية
  // -----------------------------

  void _resetToLast30Days() {
    _endDate = DateTime.now();
    _startDate = _endDate.subtract(const Duration(days: 30));
  }

  void _resetToThisMonth() {
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = now;
  }

  // -----------------------------
  // 2) تحميل البيانات
  // -----------------------------

  void _loadInitialData() async {
    try {
      await context.read<MedicineCubit>().waitForMedicines();
      _loadDispenses();
    } catch (_) {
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

  // -----------------------------
  // 3) اختيار الفترة الزمنية
  // -----------------------------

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
        _isLoading = true;
      });
      _loadDispenses();
    }
  }

  // -----------------------------
  // 4) اسم الدواء
  // -----------------------------

  String _getMedicineName(int medicineId, List<Medicine> medicines) {
    try {
      return medicines.firstWhere((m) => m.id == medicineId).name;
    } catch (_) {
      return "غير معروف (ID: $medicineId)";
    }
  }

  // -----------------------------
  // 5) الواجهة
  // -----------------------------

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd');
    final rangeText = '${dateFormat.format(_startDate)} - ${dateFormat.format(_endDate)}';

    return Scaffold(
      appBar: AppBar(
        title: Text("سجل الصرف ($rangeText)"),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            tooltip: "اختيار تاريخ",
            onPressed: _pickDateRange,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "تحديث",
            onPressed: () {
              setState(() => _isLoading = true);
              _loadDispenses();
            },
          ),
        ],
      ),

      body: Column(
        children: [

          // -----------------------------
          // 6) أزرار الفترات الزمنية
          // -----------------------------
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _resetToLast30Days();
                      _isLoading = true;
                    });
                    _loadDispenses();
                  },
                  child: const Text("آخر 30 يوم"),
                ),

                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _resetToThisMonth();
                      _isLoading = true;
                    });
                    _loadDispenses();
                  },
                  child: const Text("الشهر الحالي"),
                ),
              ],
            ),
          ),

          Expanded(
            child: BlocBuilder<MedicineCubit, MedicineState>(
              builder: (context, medicineState) {
                return BlocBuilder<DispenseCubit, DispenseState>(
                  builder: (context, dispenseState) {
                    if (_isLoading ||
                        medicineState is MedicineLoading ||
                        dispenseState is DispenseLoading ||
                        dispenseState is DispenseSaving) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (medicineState is! MedicineLoaded) {
                      return const Center(
                        child: Text("لم يتم تحميل الأدوية"),
                      );
                    }

                    final medicines = medicineState.medicines;
                    final records = dispenseState is DispenseLoaded
                        ? dispenseState.records
                        : dispenseState is DispenseSuccess
                            ? dispenseState.records
                            : [];

                    if (records.isEmpty) {
                      return const Center(
                        child: Text("لا توجد بيانات لهذا النطاق"),
                      );
                    }

                    // -----------------------------
                    // الإحصائيات الموحدة
                    // -----------------------------
                    final totalItems = records.fold<int>(0, (s, r) => s + (r.quantity as int));
                    final uniquePatients = records.map((r) => r.patientCode).toSet().length;
                    final uniqueMedicines = records.map((r) => r.medicineId).toSet().length;

                    return Column(
                      children: [

                        // -----------------------------
                        // Card الإحصائيات
                        // -----------------------------
                        Card(
                          margin: const EdgeInsets.all(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Text(
                                  "الإحصائيات",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildStat("الصرفيات", records.length.toString()),
                                    _buildStat("العناصر", totalItems.toString()),
                                    _buildStat("المرضى", uniquePatients.toString()),
                                    _buildStat("الأدوية", uniqueMedicines.toString()),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // -----------------------------
                        // ListView
                        // -----------------------------
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(8),
                            itemCount: records.length,
                            itemBuilder: (context, i) {
                              final record = records[i];
                              final medicineName = _getMedicineName(record.medicineId, medicines);

                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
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
                                      Text("التاريخ: ${DateFormat('yyyy-MM-dd – HH:mm').format(DateTime.parse(record.date))}"),
                                    ],
                                  ),
                                  trailing: Chip(
                                    label: Text("${record.quantity}x", style: const TextStyle(color: Colors.white)),
                                    backgroundColor: Colors.blue,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // ويدجت الإحصائيات
  // -----------------------------
  Widget _buildStat(String title, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

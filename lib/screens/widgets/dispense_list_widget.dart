// lib/screens/widgets/dispense_list_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pharmacy_app_new/domain/entities/dispense_record.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_state.dart';

class DispenseListWidget extends StatefulWidget {
  final String title;
  final DateTime initialStartDate;
  final DateTime initialEndDate;

  const DispenseListWidget({
    Key? key,
    required this.title,
    required this.initialStartDate,
    required this.initialEndDate,
  }) : super(key: key);

  @override
  State<DispenseListWidget> createState() => _DispenseListWidgetState();
}

class _DispenseListWidgetState extends State<DispenseListWidget> {
  late DateTime _startDate;
  late DateTime _endDate;
  Map<int, Medicine> _medicinesMap = {};

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
    _loadData();
  }

  Future<void> _loadData() async {
    final cubit = context.read<DispenseCubit>();
    await cubit.loadMedicines();
    setState(() {
      _medicinesMap = {for (var m in cubit.medicines) m.id!: m};
    });

    final start = DateFormat('yyyy-MM-dd').format(_startDate);
    final end = DateFormat('yyyy-MM-dd').format(_endDate);
    await cubit.loadDispensesByDateRange(start, end);
  }

  String _getMedicineDisplay(int medicineId) {
    final medicine = _medicinesMap[medicineId];
    if (medicine == null) return "دواء غير موجود";
    final form = medicine.form;
    final strength = medicine.strength;
    return "${medicine.name} - $form $strength";
  }

  Future<void> _deleteTransaction(DispenseRecord tx) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: const Text("هل تريد حذف هذه العملية؟"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("إلغاء")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("حذف", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final cubit = context.read<DispenseCubit>();
    await cubit.deleteDispense(tx);
  }

  Future<void> _editTransaction(DispenseRecord tx) async {
    final medicine = _medicinesMap[tx.medicineId];
    if (medicine == null) return;

    String dispenseType = tx.dispenseType;
    int quantity = tx.quantity;
    final quantityController = TextEditingController(text: quantity.toString());

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("تعديل العملية"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: dispenseType,
                items: const [
                  DropdownMenuItem(value: 'علبة', child: Text('علبة')),
                  DropdownMenuItem(value: 'حبة', child: Text('حبة')),
                ],
                onChanged: (val) {
                  if (val != null) setDialogState(() => dispenseType = val);
                },
              ),
              TextFormField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الكمية'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
            ElevatedButton(
              onPressed: () async {
                final newQty = int.tryParse(quantityController.text) ?? quantity;
                if (newQty <= 0) return;

                final cubit = context.read<DispenseCubit>();
                await cubit.updateDispense(tx, newQty, dispenseType);
                Navigator.pop(context);
              },
              child: const Text("حفظ"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            widget.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: BlocConsumer<DispenseCubit, DispenseState>(
            listener: (context, state) {
              if (state is DispenseLoaded) {
                final cubit = context.read<DispenseCubit>();
                setState(() {
                  _medicinesMap = {for (var m in cubit.medicines) m.id!: m};
                });
              } else if (state is DispenseError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            builder: (context, state) {
              if (state is DispenseLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is DispenseLoaded) {
                final transactions = state.records;
                if (transactions.isEmpty) {
                  return const Center(child: Text("لا توجد معاملات لهذا النطاق"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final tx = transactions[index];
                    final medicineName = _getMedicineDisplay(tx.medicineId);

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(medicineName),
                        subtitle: Text(
                          "الكود: ${tx.patientCode} - الكمية: ${tx.quantity} - النوع: ${tx.dispenseType} - التاريخ: ${tx.date}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editTransaction(tx),
                              tooltip: "تعديل العملية",
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteTransaction(tx),
                              tooltip: "حذف العملية",
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              } else if (state is DispenseError) {
                return Center(child: Text(state.message));
              }
              return const SizedBox();
            },
          ),
        ),
      ],
    );
  }
}

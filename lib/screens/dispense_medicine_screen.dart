import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_state.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_state.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/barcode_scan_button.dart';
import '../../../domain/entities/medicine.dart';

class DispenseMedicineScreen extends StatefulWidget {
  const DispenseMedicineScreen({super.key});

  @override
  State<DispenseMedicineScreen> createState() => _DispenseMedicineScreenState();
}

class _DispenseMedicineScreenState extends State<DispenseMedicineScreen> {
  final TextEditingController _patientCodeController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final List<Map<String, dynamic>> _selectedMedicines = [];
  String _dispenseType = "عادي";

  @override
  void initState() {
    super.initState();
    // ✅ استخدام MedicineCubit بدلاً من DispenseCubit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicineCubit>().loadMedicines();
    });
  }

  @override
  void dispose() {
    _patientCodeController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _handleBarcodes(List<String> codes) async {
    // ✅ استخدام MedicineCubit للحصول على الأدوية المحدثة
    final medicineCubit = context.read<MedicineCubit>();
    
    // ✅ تحميل الأدوية أولاً للتأكد من وجود أحدث بيانات
    await medicineCubit.loadMedicines();
    
    final state = medicineCubit.state;
    if (state is! MedicineLoaded) {
      AppSnackBar.error(context, "لم يتم تحميل الأدوية بعد");
      return;
    }
    
    final medicines = state.medicines;
    bool foundAny = false;

    for (final code in codes) {
      try {
        final medicine = medicines.firstWhere((m) => m.barcode == code);
        foundAny = true;

        final existingIndex = _selectedMedicines.indexWhere(
            (e) => e['medicine'].id == medicine.id);

        if (existingIndex >= 0) {
          setState(() {
            _selectedMedicines[existingIndex]['quantity']++;
          });
        } else {
          setState(() {
            _selectedMedicines.add({'medicine': medicine, 'quantity': 1});
          });
        }

        AppSnackBar.success(context, "تمت إضافة ${medicine.name}");
      } catch (_) {
        // تجاهل الأخطاء للمواصلة مع الباركودات الأخرى
      }
    }

    if (!foundAny) {
      AppSnackBar.warning(context, "لم يتم العثور على أي دواء بالباركود الممسوح");
    }
  }

  void _addMedicineManually() async {
    // ✅ استخدام MedicineCubit بدلاً من DispenseCubit
    final medicineCubit = context.read<MedicineCubit>();
    await medicineCubit.loadMedicines();
    
    final state = medicineCubit.state;
    if (state is! MedicineLoaded) {
      AppSnackBar.error(context, "لم يتم تحميل الأدوية بعد");
      return;
    }
    
    final medicines = state.medicines;

    final medicine = await showDialog<Medicine>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("اختر الدواء"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: medicines.length,
            itemBuilder: (context, index) {
              final med = medicines[index];
              return ListTile(
                title: Text(med.name),
                subtitle: Text("${med.form} - ${med.strength} - المتوفر: ${med.quantity}"),
                onTap: () => Navigator.pop(context, med),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
        ],
      ),
    );

    if (medicine != null) {
      final existingIndex = _selectedMedicines.indexWhere(
          (e) => e['medicine'].id == medicine.id);

      if (existingIndex >= 0) {
        setState(() {
          _selectedMedicines[existingIndex]['quantity']++;
        });
      } else {
        setState(() {
          _selectedMedicines.add({'medicine': medicine, 'quantity': 1});
        });
      }
      AppSnackBar.success(context, "تمت إضافة ${medicine.name}");
    }
  }

  void _saveDispense() {
    final state = context.read<DispenseCubit>().state;
    if (state is DispenseSaving) return;

    final patientCode = _patientCodeController.text.trim();
    if (patientCode.isEmpty) {
      AppSnackBar.warning(context, "يرجى إدخال كود المريض");
      return;
    }

    if (_selectedMedicines.isEmpty) {
      AppSnackBar.warning(context, "لم يتم اختيار أي دواء");
      return;
    }

    // ✅ التحقق من الكميات باستخدام البيانات المحدثة
    for (final item in _selectedMedicines) {
      final med = item['medicine'] as Medicine;
      final qty = item['quantity'] as int;
      if (qty > med.quantity) {
        AppSnackBar.warning(
            context, "الكمية المطلوبة لـ ${med.name} غير متوفرة");
        return;
      }
    }

    context.read<DispenseCubit>().addDispensesByBarcode(
          patientCode: patientCode,
          items: _selectedMedicines,
          dispenseType: _dispenseType,
        );
  }

  void _updateQuantity(int index, int newQuantity) {
    final item = _selectedMedicines[index];
    final med = item['medicine'] as Medicine;

    if (newQuantity <= 0) {
      setState(() {
        _selectedMedicines.removeAt(index);
      });
      AppSnackBar.success(context, "تم حذف ${med.name}");
    } else if (newQuantity <= med.quantity) {
      setState(() {
        _selectedMedicines[index]['quantity'] = newQuantity;
      });
    } else {
      AppSnackBar.warning(context, "لا توجد كمية كافية");
    }
  }

  void _deleteMedicine(int index) {
    final item = _selectedMedicines[index];
    final med = item['medicine'] as Medicine;
    
    setState(() {
      _selectedMedicines.removeAt(index);
    });
    AppSnackBar.success(context, "تم حذف ${med.name}");
  }

  void _clearAllMedicines() {
    setState(() {
      _selectedMedicines.clear();
    });
    AppSnackBar.success(context, "تم مسح جميع الأدوية");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("صرف دواء"),
        actions: [
          if (_selectedMedicines.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _clearAllMedicines,
              tooltip: "مسح الكل",
            ),
        ],
      ),
      body: BlocListener<DispenseCubit, DispenseState>(
        listener: (context, state) {
          if (state is DispenseError) {
            AppSnackBar.error(context, state.message);
          } else if (state is DispenseSuccess) {
            // مسح القائمة بعد النجاح
            setState(() {
              _selectedMedicines.clear();
              _patientCodeController.clear();
            });
            AppSnackBar.success(context, state.message);
            
            // ✅ تحديث الأدوية بعد الصرف الناجح
            context.read<MedicineCubit>().loadMedicines();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _patientCodeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "كود المريض",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              BarcodeScanButton(
                controller: _barcodeController,
                onBarcodeDetected: _handleBarcodes,
                allowMultiple: true,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _addMedicineManually,
                icon: const Icon(Icons.add),
                label: const Text("إضافة يدوية"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
              const SizedBox(height: 16),
              if (_selectedMedicines.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.medication, color: Colors.green),
                          const SizedBox(width: 8),
                          Text(
                            "الأدوية المختارة (${_selectedMedicines.length})",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        "الإجمالي: ${_calculateTotalItems()} عنصر",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _selectedMedicines.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.medication_outlined,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              "لم يتم اختيار أي دواء",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              "استخدم الماسح الضوئي أو الزر أعلاه",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _selectedMedicines.length,
                        itemBuilder: (context, index) {
                          final item = _selectedMedicines[index];
                          final med = item['medicine'] as Medicine;
                          final qty = item['quantity'] as int;

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading:
                                  const Icon(Icons.medication, color: Colors.blue),
                              title: Text(
                                med.name,
                                style:
                                    const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("الشكل: ${med.form}"),
                                  Text("الكمية: $qty / المتوفر: ${med.quantity}"),
                                  Text(
                                      "الانتهاء: ${med.expiryDate.split('T').first}"),
                                  if (qty > med.quantity)
                                    Text(
                                      "⚠ الكمية غير متوفرة",
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon:
                                        const Icon(Icons.remove, color: Colors.red),
                                    onPressed: () => _updateQuantity(index, qty - 1),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: qty > med.quantity 
                                          ? Colors.red[100] 
                                          : Colors.grey[200],
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      qty.toString(),
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: qty > med.quantity 
                                              ? Colors.red 
                                              : Colors.black),
                                    ),
                                  ),
                                  IconButton(
                                    icon:
                                        const Icon(Icons.add, color: Colors.green),
                                    onPressed: () => _updateQuantity(index, qty + 1),
                                  ),
                                  IconButton(
                                    icon:
                                        const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteMedicine(index),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 16),
              BlocBuilder<DispenseCubit, DispenseState>(
                builder: (context, state) {
                  final isSaving = state is DispenseSaving;
                  final hasInsufficientStock = _selectedMedicines.any((item) {
                    final med = item['medicine'] as Medicine;
                    final qty = item['quantity'] as int;
                    return qty > med.quantity;
                  });

                  return SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: (isSaving || _selectedMedicines.isEmpty || hasInsufficientStock) 
                          ? null 
                          : _saveDispense,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasInsufficientStock 
                            ? Colors.grey 
                            : Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                      child: isSaving
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text("جاري الحفظ..."),
                              ],
                            )
                          : Text(
                              hasInsufficientStock 
                                  ? "كميات غير متوفرة" 
                                  : "حفظ الصرف (${_calculateTotalItems()})",
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _calculateTotalItems() {
    return _selectedMedicines.fold(0, (sum, item) => sum + (item['quantity'] as int));
  }
}
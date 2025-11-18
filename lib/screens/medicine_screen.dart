import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pharmacy_app_new/core/constants/app_routes.dart';
import 'package:pharmacy_app_new/core/utils/dialogs.dart';
import 'package:pharmacy_app_new/core/utils/app_snackbar.dart';
import 'package:pharmacy_app_new/presentation/cubit/barcode_cubit/barcode_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_state.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_state.dart';
import 'package:pharmacy_app_new/presentation/cubit/import_cubit/import_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/import_cubit/import_state.dart';
import 'package:pharmacy_app_new/presentation/cubit/supplier_cubit/support_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_cubit.dart'; // ✅ أضف هذا
import 'package:pharmacy_app_new/screens/add_edit_medicine_screen.dart';
import 'package:pharmacy_app_new/screens/widgets/medicine_card.dart';
import '../domain/entities/medicine.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({Key? key}) : super(key: key);

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    // ✅ تحميل البيانات بعد بناء الـ widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicineCubit>().loadMedicines();
    });

    _searchController.addListener(() {
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 300), () {
        if (mounted) {
          context.read<MedicineCubit>().searchMedicines(_searchController.text);
        }
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToAddEditMedicine([Medicine? medicine]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(
              value: context.read<BarcodeCubit>(),
            ), // ✅ استخدام الموجود
            BlocProvider.value(value: context.read<MedicineCubit>()),
            BlocProvider.value(value: context.read<SupporterCubit>()),
          ],
          child: AddEditMedicineScreen(existingMedicine: medicine),
        ),
      ),
    ).then((_) {
      if (mounted) {
        context.read<MedicineCubit>().loadMedicines();
      }
    });
  }

  Future<void> _confirmDelete(Medicine medicine) async {
    final confirm = await AppDialogs.confirmDelete(
      context,
      itemName: "الدواء ${medicine.name}",
    );

    if (confirm && mounted) {
      try {
        await context.read<MedicineCubit>().deleteMedicine(medicine.id!);
        AppSnackBar.success(context, "✅ تم حذف الدواء بنجاح");
      } catch (e) {
        AppSnackBar.error(context, "فشل حذف الدواء: $e");
      }
    }
  }

  Widget _buildMedicineTile(Medicine medicine) {
    return MedicineCard(
      key: ValueKey(medicine.id),
      medicine: medicine,
      nameColor: medicine.quantity < 5 ? Colors.red : Colors.black,
      quantityColor: medicine.quantity < 5 ? Colors.red : Colors.black,
      expiryColor: Colors.orange,
      onEdit: () => _navigateToAddEditMedicine(medicine),
      onDelete: () => _confirmDelete(medicine),
    );
  }

  void _createInvoice(List<Medicine> medicines) {
    if (medicines.isEmpty) {
      AppSnackBar.warning(context, "لا توجد أدوية لإنشاء الوصفة");
      return;
    }

    try {
      GoRouter.of(context).push(
        AppRoutes.newPrescription,
        extra: {'Medicines': medicines, 'storeName': "مركز الامين الصحي"},
      );
    } catch (e) {
      AppSnackBar.error(context, "فشل فتح شاشة الوصفة: $e");
    }
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text("الادوية"),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: "ابحث باسم الدواء أو الباركود",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
              contentPadding: EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
      ),
      actions: [
        BlocConsumer<ImportCubit, ImportState>(
          listener: (context, state) {
            if (state is ImportSuccess) {
              AppSnackBar.success(
                context,
                'تم استيراد ${state.importedCount} صفوف بنجاح',
              );
              if (mounted) {
                context.read<MedicineCubit>().loadMedicines();
                context.read<ImportCubit>().reset();
              }
            } else if (state is ImportFailure) {
              AppSnackBar.error(context, state.message);
              if (mounted) {
                context.read<ImportCubit>().reset();
              }
            }
          },
          builder: (context, state) {
            if (state is ImportLoading) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            return IconButton(
              icon: const Icon(Icons.file_upload),
              tooltip: "استيراد من Excel",
              onPressed: () async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['xlsx'],
                );

                if (result != null && result.files.single.path != null) {
                  final file = File(result.files.single.path!);
                  context.read<ImportCubit>().importMedicines(file);
                } else {
                  AppSnackBar.warning(context, "لم يتم اختيار ملف");
                }
              },
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.receipt_long),
          tooltip: "إنشاء وصفة",
          onPressed: () {
            final state = context.read<MedicineCubit>().state;
            if (state is MedicineLoaded) {
              _createInvoice(state.medicines);
            } else {
              AppSnackBar.warning(context, "يجب تحميل الأدوية أولاً");
            }
          },
        ),
        // ✅ أضف زر التحديث
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: "تحديث الكميات",
          onPressed: () => context.read<MedicineCubit>().loadMedicines(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DispenseCubit, DispenseState>(
      listener: (context, state) {
        // ✅ عندما تكتمل عملية صرف بنجاح، أعد تحميل الأدوية
        if (state is DispenseSuccess) {
          print('🔄 تحديث قائمة الأدوية بعد الصرف الناجح');
          context.read<MedicineCubit>().loadMedicines();
        }
      },
      child: Scaffold(
        appBar: _buildAppBar(),
        body: BlocBuilder<MedicineCubit, MedicineState>(
          builder: (context, state) {
            if (state is MedicineLoading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text("جاري تحميل الأدوية..."),
                  ],
                ),
              );
            } else if (state is MedicineLoaded) {
              final medicines = state.medicines;
              if (medicines.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.medication, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        "لا توجد أدوية حالياً",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () => _navigateToAddEditMedicine(),
                        icon: const Icon(Icons.add),
                        label: const Text("إضافة دواء جديد"),
                      ),
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(8),
                itemCount: medicines.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, index) => _buildMedicineTile(medicines[index]),
              );
            } else if (state is MedicineError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text(
                      "حدث خطأ: ${state.message}",
                      style: TextStyle(fontSize: 16, color: Colors.red[700]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<MedicineCubit>().loadMedicines(),
                      child: const Text("إعادة المحاولة"),
                    ),
                  ],
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _navigateToAddEditMedicine(),
          tooltip: "إضافة دواء جديد",
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

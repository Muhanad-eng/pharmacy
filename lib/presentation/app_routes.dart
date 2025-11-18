import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacy_app_new/core/constants/app_routes.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/presentation/cubit/navigation_cubit/navigation_cubit.dart';
import 'package:pharmacy_app_new/screens/add_edit_medicine_screen.dart';
import 'package:pharmacy_app_new/screens/advanced_dispense_report_screen.dart';
import 'package:pharmacy_app_new/screens/dispense_medicine_screen.dart';
import 'package:pharmacy_app_new/screens/dispense_records_screen.dart';
import 'package:pharmacy_app_new/screens/main_shell_screen.dart';
import 'package:pharmacy_app_new/screens/medicine_screen.dart';
import 'package:pharmacy_app_new/screens/monthly_dispense_screen.dart';
import 'package:pharmacy_app_new/screens/printers_page.dart';
import 'package:pharmacy_app_new/screens/supporter_screen.dart';
import 'package:pharmacy_app_new/screens/new_prescription_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.medicines,
    routes: [
      // 🌐 ShellRoute يحتوي على جميع الصفحات الرئيسية مع البوتم نافيغيشن
      ShellRoute(
        builder: (context, state, child) => BlocProvider(
          create: (_) => NavigationCubit(),
          child: const MainShellScreen(),
        ),
        routes: [
          GoRoute(path: AppRoutes.medicines, builder: (_, __) => const MedicinesScreen()),
          GoRoute(path: AppRoutes.dispenseMedicine, builder: (_, __) => const DispenseMedicineScreen()),
          GoRoute(path: AppRoutes.dispenseRecords, builder: (_, __) => const DispenseRecordsScreen()),
          GoRoute(path: AppRoutes.monthlyDispense, builder: (_, __) => const MonthlyDispenseScreen()),
          GoRoute(path: AppRoutes.supporters, builder: (_, __) => const SupportersScreen()),
          GoRoute(path: AppRoutes.advancedReport, builder: (_, __) => const AdvancedDispenseReportScreen()),
          GoRoute(path: AppRoutes.printers, builder: (_, __) => const PrintersPage()),
        ],
      ),

      // 🧴 الصفحات الفرعية خارج الـ Shell
      // في ملف التوجيه الخاص بك
GoRoute(
  path: AppRoutes.addMedicine,
  builder: (context, state) {
    final medicine = state.extra as Medicine?;
    return AddEditMedicineScreen(existingMedicine: medicine);
  },
),
     GoRoute(
  path: AppRoutes.newPrescription,
  builder: (context, state) {
    // استلام البيانات من extra
    final extra = state.extra as Map<String, dynamic>? ?? {};
    final medicines = extra['Medicines'] as List<Medicine>? ?? [];
    final storeName = extra['storeName'] as String? ?? 'المخزن';

    return NewPrescriptionScreen(
      medicines: medicines,
      storeName: storeName,
    );
  },
),

    ],
  );
}

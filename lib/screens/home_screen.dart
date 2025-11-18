// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app_new/presentation/cubit/navigation_cubit/navigation_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/repositories/dispense_repository.dart';
import 'package:pharmacy_app_new/repositories/medicine_repository.dart';
import 'package:pharmacy_app_new/screens/advanced_dispense_report_screen.dart';
import 'package:pharmacy_app_new/screens/medicine_screen.dart';
import 'package:pharmacy_app_new/screens/add_edit_medicine_screen.dart';
import 'package:pharmacy_app_new/screens/dispense_medicine_screen.dart';
import 'package:pharmacy_app_new/screens/dispense_records_screen.dart';
import 'package:pharmacy_app_new/screens/monthly_dispense_screen.dart';
import 'package:pharmacy_app_new/screens/printers_page.dart';
import 'package:pharmacy_app_new/screens/supporter_screen.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final medicineRepo = MedicineRepository();
    final dispenseRepo = DispenseRepository();

    // نفس الكيوبت يستخدم في أكثر من صفحة
    final dispenseCubit = DispenseCubit(
      dispenseRepo: dispenseRepo,
      medicineRepo: medicineRepo,
    );

    final medicineCubit = MedicineCubit(medicineRepo)..loadMedicines();

    final pages = [
      BlocProvider.value(value: medicineCubit, child: const MedicinesScreen()),
      BlocProvider.value(value: dispenseCubit, child: const DispenseMedicineScreen()),
      BlocProvider.value(value: dispenseCubit, child: const DispenseRecordsScreen()),
      BlocProvider.value(value: dispenseCubit, child: const MonthlyDispenseScreen()),
      const SupportersScreen(),
      const AdvancedDispenseReportScreen(),
      const PrintersPage(),
    ];

    return BlocBuilder<NavigationCubit, AppPage>(
      builder: (context, state) {
        int currentIndex = AppPage.values.indexOf(state);

        return Scaffold(
          body: IndexedStack(
            index: currentIndex,
            children: pages,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) {
              context.read<NavigationCubit>().goTo(AppPage.values[index]);
            },
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.medical_services), label: 'الأدوية'),
              BottomNavigationBarItem(icon: Icon(Icons.local_pharmacy), label: 'صرف دواء'),
              BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'سجلات الصرف'),
              BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'الصرف الشهري'),
              BottomNavigationBarItem(icon: Icon(Icons.handshake), label: 'الداعمون'),
              BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'التقارير'),
              BottomNavigationBarItem(icon: Icon(Icons.print), label: 'الطابعات'),
            ],
          ),
        );
      },
    );
  }
}

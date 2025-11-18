import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app_new/presentation/cubit/navigation_cubit/navigation_cubit.dart';
import 'package:pharmacy_app_new/screens/advanced_dispense_report_screen.dart';
import 'package:pharmacy_app_new/screens/dispense_medicine_screen.dart';
import 'package:pharmacy_app_new/screens/dispense_records_screen.dart';
import 'package:pharmacy_app_new/screens/medicine_screen.dart';
import 'package:pharmacy_app_new/screens/monthly_dispense_screen.dart';
import 'package:pharmacy_app_new/screens/printers_page.dart';
import 'package:pharmacy_app_new/screens/supporter_screen.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, AppPage>(
      builder: (context, currentPage) {
        final pages = [
          const MedicinesScreen(),
          const DispenseMedicineScreen(),
          const DispenseRecordsScreen(),
          const MonthlyDispenseScreen(),
          const SupportersScreen(),
          const AdvancedDispenseReportScreen(),
          const PrintersPage(),
        ];

        return Scaffold(
          // لا نضع AppBar هنا، كل صفحة لها AppBar مستقل
          body: IndexedStack(
            index: currentPage.index,
            children: pages,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentPage.index,
            type: BottomNavigationBarType.fixed,
            onTap: (index) {
              final newPage = AppPage.values[index];
              context.read<NavigationCubit>().goTo(newPage);
            },
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.medical_services), label: 'الأدوية'),
              BottomNavigationBarItem(icon: Icon(Icons.local_hospital), label: 'صرف دواء'),
              BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'سجل الصرف'),
              BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'الصرف الشهري'),
              BottomNavigationBarItem(icon: Icon(Icons.people), label: 'الموردين'),
              BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'تقرير متقدم'),
              BottomNavigationBarItem(icon: Icon(Icons.print), label: 'الطابعات'), 
            ],
          ),
        );
      },
    );
  }
}

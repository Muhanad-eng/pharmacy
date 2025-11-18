import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pharmacy_app_new/core/constants/app_theme.dart';
import 'package:pharmacy_app_new/data/database/printer_operations.dart';
import 'package:pharmacy_app_new/presentation/app_routes.dart';
import 'package:pharmacy_app_new/presentation/cubit/barcode_cubit/barcode_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/dispense_cubit/dispense_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/import_cubit/import_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/navigation_cubit/navigation_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/printer_cubit/printer_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/supplier_cubit/support_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/theme_cubit/theme_cubit.dart';
import 'package:pharmacy_app_new/repositories/dispense_repository.dart';
import 'package:pharmacy_app_new/repositories/medicine_repository.dart';
import 'package:pharmacy_app_new/repositories/printer_repository_impl.dart';
import 'package:pharmacy_app_new/repositories/supporter_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final medicineRepository = MedicineRepository();
  final dispenseRepository = DispenseRepository();
  final supporterRepository = SupporterRepository();

  runApp(
    ScreenUtilInit(
      designSize: const Size(390, 844), // اختر مقاسات تصميمك
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            // الأدوية
            BlocProvider(
              lazy: false,
              create: (_) => MedicineCubit(medicineRepository),
            ),

            // الموردين
            BlocProvider(
              lazy: false,
              create: (_) => SupporterCubit(supporterRepository),
            ),

            // الباركود
            BlocProvider(create: (_) => BarcodeCubit()),

            // التنقل
            BlocProvider(create: (_) => NavigationCubit()),

            // الثيم
            BlocProvider(create: (_) => ThemeCubit()),

            // الصرفيات
            BlocProvider(
              lazy: false,
              create: (_) => DispenseCubit(
                dispenseRepo: dispenseRepository,
                medicineRepo: medicineRepository,
              )..loadMedicines(),
            ),

            // استيراد الأدوية
            BlocProvider(create: (_) => ImportCubit()),

            // الطابعات
            BlocProvider(
              create: (_) =>
                  PrinterCubit(PrinterRepositoryImpl(PrinterOperations())),
            ),
          ],
          child: const MyApp(),
        );
      },
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Pharmacy App',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          routerConfig: AppRouter.router,
        );
      },
    );
  }
}

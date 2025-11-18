import 'package:flutter_bloc/flutter_bloc.dart';
/// تعريف الصفحات الرئيسية في التطبيق
enum AppPage {
  medicines,
  dispenseMedicine,
  dispenseRecords,
  monthlyDispense,
  supporters,
  advancedReport,
  printers,
}

/// Cubit لإدارة التنقل بين الصفحات
class NavigationCubit extends Cubit<AppPage> {
  NavigationCubit() : super(AppPage.medicines);

  void goTo(AppPage page) => emit(page);
}

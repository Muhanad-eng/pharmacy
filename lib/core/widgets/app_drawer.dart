
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:pharmacy_app_new/presentation/cubit/theme_cubit/theme_cubit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Drawer(
      child: SingleChildScrollView(
        child: Column(
          children: [
           UserAccountsDrawerHeader(
  accountName: FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerRight,
    child: Text(
      'المهندس مهند مواس القزمة',
      style: TextStyle(fontSize: 18.sp),
    ),
  ),
  accountEmail: Row(
    textDirection: TextDirection.rtl,
    children: [
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            '+963951626005',
            style: TextStyle(fontSize: 16.sp),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      SizedBox(width: 12.w), // المسافة بين الرقم وزر واتساب
      InkWell(
        onTap: () {
          // فتح واتساب
          final phone = '+963951626005';
          final url = 'https://wa.me/$phone';
          launchUrlString(url, mode: LaunchMode.externalApplication);
        },
        child:Tooltip(
  message: 'انقر للمراسلة',
  child: FaIcon(
    FontAwesomeIcons.whatsapp,
    color: Colors.white,
    size: 20.sp,
  ),
)
      ),
    ],
  ),
  currentAccountPicture: CircleAvatar(
    backgroundColor: Colors.grey.shade300,
    child: Icon(Icons.person, size: 30.sp),
  ),
)

,
            ListTile(
              leading: Icon(Icons.brightness_6, color: theme.iconTheme.color),
              title: Text(
                'الوضع الداكن / الفاتح',
                style: TextStyle(color: theme.textTheme.bodyLarge?.color),
              ),
              onTap: () {
                context.read<ThemeCubit>().toggleTheme();
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.info, color: theme.iconTheme.color),
              title: Text(
                'حول التطبيق',
                style: TextStyle(color: theme.textTheme.bodyLarge?.color),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            const Divider(),
           
          ],
        ),
      ),
    );
  }
}

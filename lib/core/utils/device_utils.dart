// lib/core/utils/device_utils.dart
import 'package:flutter/material.dart';

/// أدوات مساعدة للكشف عن نوع الجهاز
class DeviceUtils {
  /// الكشف التلقائي إذا كان الجهاز تابلت
  static bool isTablet(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    // كشف مبسط: إذا كان العرض أكبر من 600 فهو غالباً تابلت
    bool detectedAsTablet = screenWidth > 600;
    
    // أو إذا كان نسبة العرض إلى الارتفاع تشير إلى تابلت
    if (screenWidth > screenHeight && screenWidth > 700) {
      detectedAsTablet = true;
    }
    
    return detectedAsTablet;
  }

  /// الحصول على معلومات الجهاز للتسجيل
  static String getDeviceInfo(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTabletDevice = isTablet(context);
    
    return '''
📱 معلومات الجهاز:
• العرض: ${screenWidth.toStringAsFixed(1)}
• الارتفاع: ${screenHeight.toStringAsFixed(1)}
• النوع: ${isTabletDevice ? 'تابلت' : 'هاتف'}
• وضع الطباعة: ${isTabletDevice ? 'RawBT' : 'USB مباشر'}
''';
  }
}
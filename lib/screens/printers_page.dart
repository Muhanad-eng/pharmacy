import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pharmacy_app_new/core/services/printer_service.dart';
import 'package:pharmacy_app_new/core/utils/app_snackbar.dart';
import 'package:pharmacy_app_new/core/utils/device_utils.dart';
import 'package:pharmacy_app_new/core/widgets/bluetooth_discovery_dialog.dart';
import 'package:pharmacy_app_new/core/widgets/custom_app_bar.dart';
import 'package:pharmacy_app_new/core/widgets/printer_dialog.dart';
import 'package:pharmacy_app_new/domain/entities/enums/printer_type.dart';
import 'package:pharmacy_app_new/domain/entities/printer.dart';
import 'package:pharmacy_app_new/presentation/cubit/printer_cubit/printer_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/printer_cubit/printer_state.dart';


class PrintersPage extends StatefulWidget {
 

  const PrintersPage({Key? key}) : super(key: key);

  @override
  State<PrintersPage> createState() => _PrintersPageState();
}

class _PrintersPageState extends State<PrintersPage> {
 @override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _initializePage();
  });
}

  /// تهيئة الصفحة - الكشف عن نوع الجهاز وتحميل الطابعات
  void _initializePage() {
    PrinterService.instance.autoDetectDeviceType(context);
    context.read<PrinterCubit>().loadPrinters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButtons(),
    );
  }

  /// بناء شريط التطبيق
  PreferredSizeWidget _buildAppBar() {
    return CustomAppBar(
      title: 'إدارة الطابعات',
      actions: [
        // زر اكتشاف طابعات بلوتوث
        IconButton(
          icon: Icon(Icons.bluetooth_searching, size: 24.sp),
          tooltip: 'بحث عن طابعات بلوتوث',
          onPressed: _handleBluetoothDiscovery,
        ),
        // زر إرشادات الطباعة
        
      ],
    );
  }

  /// بناء جسم الصفحة
  Widget _buildBody() {
    return Column(
      children: [
        _buildDeviceStatusBanner(context),
        Expanded(
          child: BlocConsumer<PrinterCubit, PrinterState>(
            listener: _handleStateChanges,
            builder: (context, state) => _buildContent(state),
          ),
        ),
      ],
    );
  }

  /// التعامل مع تغييرات الحالة
  void _handleStateChanges(BuildContext context, PrinterState state) {
    if (state is PrinterError) {
      AppSnackBar.error(context, state.message);
    } else if (state is DefaultPrinterSet) {
      AppSnackBar.success(
        context,
        '✅ تم تعيين ${state.defaultPrinter.name} كطابعة افتراضية',
      );
    } else if (state is PrinterDeleted) {
      AppSnackBar.success(context, '✅ تم حذف الطابعة بنجاح');
    } else if (state is BluetoothPrinterPaired) {
      AppSnackBar.success(
        context, 
        '✅ تم اقتران ${state.printer.name} بنجاح'
      );
    }
  }

  /// بناء المحتوى حسب الحالة
  Widget _buildContent(PrinterState state) {
    if (state is PrinterLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is PrinterLoaded) {
      return _buildPrintersList(state);
    }

    if (state is PrinterError) {
      return _buildErrorState(state);
    }

    return const SizedBox.shrink();
  }

  /// بناء قائمة الطابعات
  Widget _buildPrintersList(PrinterLoaded state) {
    final printers = _getFilteredPrinters(state.printers);

    if (printers.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      itemCount: printers.length,
      itemBuilder: (context, index) {
        final printer = printers[index];
        return _buildPrinterCard(context, printer, state.defaultPrinter);
      },
    );
  }

  /// تصفية الطابعات حسب العيادة
  List<MyPrinterDevice> _getFilteredPrinters(List<MyPrinterDevice> printers) {
    
    
    return printers.toList();
  }

  /// بناء حالة فارغة
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.print, size: 64.sp, color: Colors.grey),
          SizedBox(height: 16.h),
          Text(
            'لا توجد طابعات',
            style: TextStyle(fontSize: 18.sp, color: Colors.grey),
          ),
          SizedBox(height: 8.h),
          Text(
            'انقر على + لإضافة طابعة جديدة',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey),
          ),
          SizedBox(height: 16.h),
          ElevatedButton.icon(
            icon: Icon(Icons.bluetooth, size: 20.sp),
            label: const Text('بحث عن طابعات بلوتوث'),
            onPressed: _showBluetoothDiscovery,
          ),
        ],
      ),
    );
  }

  /// بناء حالة الخطأ
  Widget _buildErrorState(PrinterError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
          SizedBox(height: 16.h),
          Text('حدث خطأ', style: TextStyle(fontSize: 18.sp, color: Colors.red)),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Text(
              state.message,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 16.h),
          ElevatedButton(
            onPressed: _reloadPrinters,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  /// بناء أزرار الإضافة العائمة
  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // زر إضافة طابعة بلوتوث
        FloatingActionButton(
          heroTag: 'bluetooth_fab',
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          mini: true,
          child: Icon(Icons.bluetooth, size: 20.sp),
          onPressed: _showBluetoothDiscovery,
          tooltip: 'إضافة طابعة بلوتوث',
        ),
        SizedBox(height: 8.h),
        // زر إضافة طابعة عادية
        FloatingActionButton(
          heroTag: 'add_printer_fab',
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          child: Icon(Icons.add, size: 24.sp),
          onPressed: _showPrinterFormDialog,
          tooltip: 'إضافة طابعة جديدة',
        ),
      ],
    );
  }

  /// 🔥 بناء بانر حالة الجهاز
  Widget _buildDeviceStatusBanner(BuildContext context) {
    final isTablet = DeviceUtils.isTablet(context);
    final color = isTablet ? Colors.orange : Colors.blue;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isTablet ? Icons.tablet : Icons.phone_android,
            size: 20.sp,
            color: color,
          ),
          SizedBox(width: 8.w),
          Text(
            isTablet ? 'وضع التابلت - سيتم استخدام RawBT' : 'وضع الهاتف - اتصال مباشر',
            style: TextStyle(
              fontSize: 12.sp,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (!isTablet) ..._buildBluetoothInfo(color),
        ],
      ),
    );
  }

  /// بناء معلومات البلوتوث للهواتف
  List<Widget> _buildBluetoothInfo(Color color) {
    return [
      SizedBox(width: 8.w),
      Icon(Icons.bluetooth, size: 16.sp, color: color),
      SizedBox(width: 4.w),
      Text(
        'بلوتوث مدعوم',
        style: TextStyle(fontSize: 10.sp, color: color),
      ),
    ];
  }

  /// بناء بطاقة الطابعة
  Widget _buildPrinterCard(
    BuildContext context,
    MyPrinterDevice printer,
    MyPrinterDevice? defaultPrinter,
  ) {
    final isDefault = defaultPrinter?.id == printer.id;

    return Card(
      margin: EdgeInsets.symmetric(vertical: 6.h),
      elevation: 2.h,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: isDefault
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        leading: _buildPrinterIcon(printer.type),
        title: _buildPrinterTitle(context, printer, isDefault),
        subtitle: _buildPrinterSubtitle(printer),
        trailing: _buildPrinterActions(context, printer, isDefault),
      ),
    );
  }

  /// بناء أيقونة الطابعة
  Widget _buildPrinterIcon(DevicePrinterType type) {
    return Container(
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: _getDevicePrinterTypeColor(type),
        shape: BoxShape.circle,
      ),
      child: Icon(
        _getDevicePrinterTypeIcon(type),
        size: 20.sp,
        color: Colors.white,
      ),
    );
  }

  /// بناء عنوان الطابعة
  Widget _buildPrinterTitle(BuildContext context, MyPrinterDevice printer, bool isDefault) {
    return Row(
      children: [
        Text(
          printer.name,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: isDefault ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
        if (isDefault) ..._buildDefaultBadge(context),
      ],
    );
  }

  /// بناء شارة الطابعة الافتراضية
  List<Widget> _buildDefaultBadge(BuildContext context) {
    return [
      SizedBox(width: 8.w),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Text(
          'افتراضي',
          style: TextStyle(
            fontSize: 10.sp,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ];
  }

  /// بناء المعلومات الفرعية للطابعة
  Widget _buildPrinterSubtitle(MyPrinterDevice printer) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getDevicePrinterTypeName(printer.type),
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
        ),
        if (printer.address != null && printer.address!.isNotEmpty) ...[
          SizedBox(height: 2.h),
          Text(
            'عنوان: ${printer.address}',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
          ),
        ],
        if (printer.vendorId != null) ...[
          SizedBox(height: 2.h),
          Text(
            'Vendor: ${printer.vendorId}',
            style: TextStyle(fontSize: 10.sp, color: Colors.grey[400]),
          ),
        ],
      ],
    );
  }

  /// بناء أزرار الإجراءات للطابعة
  Widget _buildPrinterActions(BuildContext context, MyPrinterDevice printer, bool isDefault) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (printer.type == DevicePrinterType.bluetooth) 
          _buildBluetoothTestButton(printer),
        if (!isDefault) 
          _buildSetDefaultButton(printer),
        _buildTestPrintButton(printer),
        _buildEditButton(printer),
        _buildDeleteButton(printer),
      ],
    );
  }

  /// زر اختبار البلوتوث
  Widget _buildBluetoothTestButton(MyPrinterDevice printer) {
    return IconButton(
      icon: Icon(Icons.bluetooth, size: 22.sp, color: Colors.blue),
      tooltip: 'اختبار اتصال بلوتوث',
      onPressed: () => _testBluetoothConnection(context, printer),
    );
  }

  /// زر التعيين كافتراضي
  Widget _buildSetDefaultButton(MyPrinterDevice printer) {
    return IconButton(
      icon: Icon(Icons.star_border, size: 22.sp),
      tooltip: 'تعيين كافتراضي',
      onPressed: () => context.read<PrinterCubit>().setDefaultPrinter(printer),
    );
  }

  /// زر اختبار الطباعة
  Widget _buildTestPrintButton(MyPrinterDevice printer) {
    return IconButton(
      icon: Icon(Icons.print, size: 22.sp),
      tooltip: 'اختبار الطباعة',
      onPressed: () => _testPrinter(context, printer),
    );
  }

  /// زر التعديل
  Widget _buildEditButton(MyPrinterDevice printer) {
    return IconButton(
      icon: Icon(Icons.edit, size: 22.sp, color: Colors.blue),
      tooltip: 'تعديل',
      onPressed: () => _showPrinterFormDialog(printer: printer),
    );
  }

  /// زر الحذف
  Widget _buildDeleteButton(MyPrinterDevice printer) {
    return IconButton(
      icon: Icon(Icons.delete, size: 22.sp, color: Colors.red),
      tooltip: 'حذف',
      onPressed: () => _showDeleteConfirmation(context, printer),
    );
  }

  // ========== Handlers ========== //

  void _handleBluetoothDiscovery() {
    if (!mounted) return;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PrinterCubit>().discoverBluetoothPrinters(context: context);
    });
  }

  void _showBluetoothDiscovery() {
    if (!mounted) return;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => const BluetoothDiscoveryDialog(),
      );
    });
  }

  void _showPrinterFormDialog({MyPrinterDevice? printer}) {
    if (!mounted) return;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => PrinterFormDialog(
          printer: printer,
          
        ),
      );
    });
  }

  void _reloadPrinters() {
    if (!mounted) return;
    context.read<PrinterCubit>().loadPrinters();
  }

  Future<void> _testPrinter(BuildContext context, MyPrinterDevice printer) async {
    try {
      await PrinterService.instance.testPrint(
        context: context,
        device: printer,
      );
    } catch (e) {
      if (mounted) {
        AppSnackBar.error(context, 'فشل في اختبار الطباعة: $e');
      }
    }
  }

  Future<void> _testBluetoothConnection(BuildContext context, MyPrinterDevice printer) async {
    try {
      if (mounted) {
        AppSnackBar.warning(context, '🔗 جاري اختبار اتصال البلوتوث...');
      }
      await context.read<PrinterCubit>().testBluetoothPrinter(printer);
      if (mounted) {
        AppSnackBar.success(context, '✅ اتصال البلوتوث يعمل بشكل صحيح');
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.error(context, '❌ فشل اختبار الاتصال: $e');
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context, MyPrinterDevice printer) {
    if (!mounted) return;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد من حذف الطابعة "${printer.name}"؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                context.read<PrinterCubit>().deletePrinter(printer);
              },
              child: const Text('حذف', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    });
  }

  // ========== Utilities ========== //

  Color _getDevicePrinterTypeColor(DevicePrinterType type) {
    return switch (type) {
      DevicePrinterType.usb => Colors.blue,
      DevicePrinterType.bluetooth => Colors.green,
      DevicePrinterType.network => Colors.orange,
      DevicePrinterType.normal => Colors.purple,
    
    };
  }

  IconData _getDevicePrinterTypeIcon(DevicePrinterType type) {
    return switch (type) {
      DevicePrinterType.usb => Icons.usb,
      DevicePrinterType.bluetooth => Icons.bluetooth,
      DevicePrinterType.network => Icons.wifi,
      DevicePrinterType.normal => Icons.print,
     
    };
  }

  String _getDevicePrinterTypeName(DevicePrinterType type) {
    return switch (type) {
      DevicePrinterType.usb => 'USB',
      DevicePrinterType.bluetooth => 'بلوتوث',
      DevicePrinterType.network => 'واي فاي',
      DevicePrinterType.normal => 'عادية',
    };
  }
}
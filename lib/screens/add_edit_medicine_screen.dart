import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app_new/core/utils/app_snackbar.dart';
import 'package:pharmacy_app_new/core/utils/dialogs.dart';
import 'package:pharmacy_app_new/core/utils/validators.dart';
import 'package:pharmacy_app_new/core/widgets/barcode_scan_button.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/medicine_cubit/medicine_state.dart';
import 'package:pharmacy_app_new/presentation/cubit/supplier_cubit/support_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/supplier_cubit/supporter_state.dart';
import 'package:pharmacy_app_new/core/services/barcode_service.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;

class AddEditMedicineScreen extends StatefulWidget {
  final Medicine? existingMedicine;

  const AddEditMedicineScreen({Key? key, this.existingMedicine})
      : super(key: key);

  @override
  State<AddEditMedicineScreen> createState() => _AddEditMedicineScreenState();
}

class _AddEditMedicineScreenState extends State<AddEditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _strengthController = TextEditingController();

  String? _selectedForm;
  int? _selectedSupporterId;
  DateTime? _selectedExpiryDate;

  final List<String> _forms = [
    "حب",
    "شراب",
    "امبول",
    "مرهم",
    "كبسول",
    "بخاخ",
    "تحاميل",
    "كريم",
    "لوشن",
    "غسول"
  ];

  @override
  void initState() {
    super.initState();
    _initializeFormData();
    context.read<SupporterCubit>().loadSupporters();
  }

  void _initializeFormData() {
    final med = widget.existingMedicine;
    if (med != null) {
      _nameController.text = med.name;
      _barcodeController.text = med.barcode;
      _quantityController.text = med.quantity.toString();
      _selectedForm = med.form;
      _strengthController.text = med.strength;
      _selectedSupporterId = med.supporterId;
      try {
        _selectedExpiryDate = DateTime.parse(med.expiryDate);
      } catch (_) {
        _selectedExpiryDate = null;
      }
    }
  }

  Future<void> _pickExpiryDate() async {
    final today = DateTime.now();
    final lastDate = DateTime(today.year + 5, today.month, today.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiryDate ?? today,
      firstDate: today,
      lastDate: lastDate,
      helpText: 'اختر تاريخ الانتهاء',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedExpiryDate = picked;
      });
    }
  }

  void _saveMedicine() {
    if (_formKey.currentState?.validate() != true) return;

    if (_selectedExpiryDate == null) {
      AppSnackBar.warning(context, "يرجى اختيار تاريخ الانتهاء");
      return;
    }

    if (_selectedForm == null) {
      AppSnackBar.warning(context, "يرجى اختيار الشكل الصيدلاني");
      return;
    }

    final cubit = context.read<MedicineCubit>();
    final medicine = Medicine(
      id: widget.existingMedicine?.id,
      name: _nameController.text.trim(),
      barcode: _barcodeController.text.trim(),
      quantity: int.tryParse(_quantityController.text.trim()) ?? 0,
      form: _selectedForm!,
      expiryDate: _selectedExpiryDate!.toIso8601String(),
      strength: _strengthController.text.trim(),
      supporterId: _selectedSupporterId!,
    );

    if (widget.existingMedicine == null) {
      cubit.addMedicine(medicine);
    } else {
      cubit.updateMedicine(medicine);
    }
  }

  String _getAppBarTitle() {
    return widget.existingMedicine != null ? "تعديل دواء" : "إضافة دواء جديد";
  }

  Future<void> _printBarcode() async {
    final code = _barcodeController.text.trim();
    if (code.isEmpty) {
      AppSnackBar.warning(context, "لا يوجد باركود للطباعة");
      return;
    }

    final pdf = pw.Document();
    final barcodeSvg = BarcodeService.generateBarcodeImage(code, width: 300, height: 100);

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Center(
          child: pw.SvgImage(svg: String.fromCharCodes(barcodeSvg)),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MedicineCubit, MedicineState>(
      listener: (context, state) {
        if (state is MedicineOperationSuccess) {
          AppSnackBar.success(context, state.message);
          if (mounted) Navigator.pop(context);
        } else if (state is MedicineError) {
          AppSnackBar.error(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_getAppBarTitle()),
          actions: [
            if (widget.existingMedicine != null)
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: _confirmDelete,
              ),
            IconButton(
              icon: const Icon(Icons.print),
              onPressed: _printBarcode,
            ),
          ],
        ),
        body: _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildNameField(),
            const SizedBox(height: 12),
            _buildQuantityField(),
            const SizedBox(height: 12),
            _buildFormDropdown(),
            const SizedBox(height: 12),
            _buildStrengthField(),
            const SizedBox(height: 12),
            _buildSupporterDropdown(),
            const SizedBox(height: 12),
            _buildExpiryDateField(),
            const SizedBox(height: 12),
            _buildBarcodeField(),
            const SizedBox(height: 24),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: "اسم الدواء",
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.medication),
      ),
      validator: (v) => Validators.validateNotEmpty(v, "اسم الدواء"),
    );
  }

  Widget _buildQuantityField() {
    return TextFormField(
      controller: _quantityController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: "الكمية",
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.inventory_2),
      ),
      validator: (v) => Validators.validateQuantity(int.tryParse(v?.trim() ?? '')),
    );
  }

  Widget _buildFormDropdown() {
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(
        labelText: "الشكل الصيدلاني",
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.format_shapes),
      ),
      value: _selectedForm,
      items: _forms.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
      onChanged: (v) => setState(() => _selectedForm = v),
      validator: (v) => v == null ? "يرجى اختيار الشكل الصيدلاني" : null,
    );
  }

  Widget _buildStrengthField() {
    return TextFormField(
      controller: _strengthController,
      decoration: const InputDecoration(
        labelText: "التركيز",
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.science),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9/]'))],
      validator: (v) => Validators.validateStrength(v),
    );
  }

  Widget _buildSupporterDropdown() {
    return BlocBuilder<SupporterCubit, SupporterState>(
      builder: (context, state) {
        if (state is SupporterLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is SupporterLoaded) {
          final supporters = state.supporters;
          return DropdownButtonFormField<int>(
            decoration: const InputDecoration(
              labelText: "المورد",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            value: _selectedSupporterId,
            items: supporters
                .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                .toList(),
            onChanged: (v) => setState(() => _selectedSupporterId = v),
            validator: (v) => v == null ? "يرجى اختيار المورد" : null,
          );
        } else if (state is SupporterError) {
          return Text(state.message, style: const TextStyle(color: Colors.red));
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildExpiryDateField() {
    return InkWell(
      onTap: _pickExpiryDate,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: "تاريخ الانتهاء",
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedExpiryDate == null
                  ? "اختر التاريخ"
                  : "${_selectedExpiryDate!.year}-${_selectedExpiryDate!.month.toString().padLeft(2, '0')}-${_selectedExpiryDate!.day.toString().padLeft(2, '0')}",
            ),
            Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
          ],
        ),
      ),
    );
  }

  Widget _buildBarcodeField() {
  return Column(
    children: [
      // حقل الباركود
      TextFormField(
        controller: _barcodeController,
        decoration: const InputDecoration(
          labelText: "الباركود",
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.qr_code),
        ),
        validator: (v) => Validators.validateNotEmpty(v, "الباركود"),
      ),
      const SizedBox(height: 12),
      
      // صف الأزرار
      Row(
        children: [
          // زر المسح - يأخذ معظم المساحة
          Expanded(
            flex: 3,
            child: BarcodeScanButton(
              controller: _barcodeController,
              onBarcodeDetected: (codes) {
                if (codes.isNotEmpty) _barcodeController.text = codes.first;
              },
            ),
          ),
          const SizedBox(width: 8),
          // زر التوليد - حجم ثابت
          Expanded(
            flex: 1,
            child: ElevatedButton(
              onPressed: () {
                final code = BarcodeService.generateUniqueBarcode();
                _barcodeController.text = code;
              },
              child: const Text("توليد"),
            ),
          ),
        ],
      ),
    ],
  );
}

  Widget _buildSaveButton() {
    final isEdit = widget.existingMedicine != null;
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: isEdit ? Colors.orange : Colors.teal,
        minimumSize: const Size.fromHeight(50),
      ),
      onPressed: _saveMedicine,
      icon: Icon(isEdit ? Icons.update : Icons.save),
      label: Text(isEdit ? "تحديث الدواء" : "حفظ الدواء"),
    );
  }

  void _confirmDelete() async {
    final confirm = await AppDialogs.confirmDelete(
      context,
      itemName: "الدواء ${_nameController.text}",
    );

    if (confirm && mounted) {
      context.read<MedicineCubit>().deleteMedicine(widget.existingMedicine!.id!);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _quantityController.dispose();
    _strengthController.dispose();
    super.dispose();
  }
}

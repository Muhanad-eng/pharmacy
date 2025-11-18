import 'package:flutter/material.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';
import 'package:pharmacy_app_new/screens/prescription_screen.dart';

class NewPrescriptionScreen extends StatefulWidget {
  final List<Medicine> medicines;
  final String storeName;

  const NewPrescriptionScreen({
    Key? key,
    required this.medicines,
    required this.storeName,
  }) : super(key: key);

  @override
  State<NewPrescriptionScreen> createState() => _NewPrescriptionScreenState();
}

class _NewPrescriptionScreenState extends State<NewPrescriptionScreen> {
  final List<Medicine> _selectedMedicines = [];
  final Map<int, int> _selectedQuantities = {};
  final Map<int, TextEditingController> _quantityControllers = {};
  final TextEditingController _searchController = TextEditingController();
  List<Medicine> _filteredMedicines = [];

  @override
  void initState() {
    super.initState();
    // تهيئة الـ controllers للأدوية المتاحة
    for (final med in widget.medicines) {
      _quantityControllers[med.id!] = TextEditingController(text: "1");
    }
    // تهيئة القائمة المفلترة بجميع الأدوية
    _filteredMedicines = List.from(widget.medicines);
    
    // إضافة listener للبحث
    _searchController.addListener(_filterMedicines);
  }

  @override
  void dispose() {
    // تنظيف جميع الـ controllers
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  /// فلترة الأدوية حسب نص البحث
  void _filterMedicines() {
    final query = _searchController.text.toLowerCase().trim();
    
    setState(() {
      if (query.isEmpty) {
        _filteredMedicines = List.from(widget.medicines);
      } else {
        _filteredMedicines = widget.medicines.where((medicine) {
          return medicine.name.toLowerCase().contains(query) ||
                 medicine.barcode.toLowerCase().contains(query) ||
                 medicine.form.toLowerCase().contains(query) ||
                 (medicine.strength.toLowerCase().contains(query) );
        }).toList();
      }
    });
  }

  /// مسح نص البحث
  void _clearSearch() {
    _searchController.clear();
    // سيتم التحديث تلقائياً بواسطة الـ listener
  }

  void _onMedicineSelected(Medicine med, bool selected) {
    setState(() {
      if (selected) {
        _selectedMedicines.add(med);
        _selectedQuantities[med.id!] = 1;
        _quantityControllers[med.id!]?.text = "1";
      } else {
        _selectedMedicines.removeWhere((m) => m.id == med.id);
        _selectedQuantities.remove(med.id!);
      }
    });
  }

  void _onQuantityChanged(Medicine med, String value) {
    final qty = int.tryParse(value) ?? 1;
    if (qty > 0) {
      setState(() {
        _selectedQuantities[med.id!] = qty;
      });
    }
  }

  void _navigateToPrescription() {
    final medicinesWithQuantities = _selectedMedicines.map((m) {
      final quantity = _selectedQuantities[m.id!] ?? 1;
      
      // ✅ إنشاء كائن Medicine جديد بالكمية المختارة
      return Medicine(
        id: m.id,
        name: m.name,
        barcode: m.barcode,
        form: m.form,
        strength: m.strength,
        quantity: quantity,
        supporterId: m.supporterId,
        expiryDate: m.expiryDate,
      );
    }).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PrescriptionScreen(
          medicines: medicinesWithQuantities,
           pharmacyName: 'مركز الامين',
        ),
      ),
    );
  }

  Widget _buildMedicineItem(Medicine med) {
    final isSelected = _selectedMedicines.any((m) => m.id == med.id);
    final availableQuantity = med.quantity;
    final selectedQuantity = _selectedQuantities[med.id!] ?? 1;
    final hasInsufficientStock = selectedQuantity > availableQuantity;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: Checkbox(
          value: isSelected,
          onChanged: (val) => _onMedicineSelected(med, val == true),
        ),
        title: Text(
          med.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: hasInsufficientStock ? Colors.red : Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${med.form} - ${med.strength}"),
            Text(
              "المتوفر: $availableQuantity",
              style: TextStyle(
                color: availableQuantity < 10 ? Colors.orange : Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (hasInsufficientStock)
              Text(
                "⚠ الكمية المطلوبة غير متوفرة",
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
              ),
          ],
        ),
        trailing: isSelected
            ? SizedBox(
                width: 80,
                child: TextField(
                  controller: _quantityControllers[med.id!],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "الكمية",
                    border: const OutlineInputBorder(),
                    errorText: hasInsufficientStock ? "!" : null,
                    errorStyle: const TextStyle(height: 0, fontSize: 0),
                  ),
                  onChanged: (value) => _onQuantityChanged(med, value),
                ),
              )
            : null,
      ),
    );
  }

  bool get _hasInsufficientStock {
    return _selectedMedicines.any((med) {
      final selectedQty = _selectedQuantities[med.id!] ?? 1;
      return selectedQty > med.quantity;
    });
  }

  bool get _canProceed {
    return _selectedMedicines.isNotEmpty && !_hasInsufficientStock;
  }

  // ✅ إصلاح نوع البيانات في fold
  int get _totalSelectedItems {
    return _selectedQuantities.values.fold<int>(0, (sum, qty) => sum + qty);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("إنشاء وصفة جديدة (${_selectedMedicines.length})"),
        actions: [
          if (_selectedMedicines.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all),
              tooltip: "مسح الكل",
              onPressed: () {
                setState(() {
                  _selectedMedicines.clear();
                  _selectedQuantities.clear();
                  for (final controller in _quantityControllers.values) {
                    controller.text = "1";
                  }
                });
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // ✅ صندوق البحث
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "ابحث عن دواء بالاسم، الباركود، أو الشكل...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          
          // ✅ عدد النتائج
          if (_searchController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    "عدد النتائج: ${_filteredMedicines.length}",
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _clearSearch,
                    child: const Text("إظهار الكل"),
                  ),
                ],
              ),
            ),
          
          // ✅ قائمة الأدوية المفلترة
          Expanded(
            child: _filteredMedicines.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "لا توجد نتائج للبحث",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"${_searchController.text}"',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _clearSearch,
                          child: const Text("عرض جميع الأدوية"),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _filteredMedicines.length,
                    itemBuilder: (context, index) => 
                        _buildMedicineItem(_filteredMedicines[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: _selectedMedicines.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _canProceed ? _navigateToPrescription : null,
              backgroundColor: _canProceed ? null : Colors.grey,
              icon: const Icon(Icons.receipt_long),
              label: Text(
                _hasInsufficientStock ? "كميات غير متوفرة" : "عرض الوصفة",
              ),
              tooltip: _canProceed ? "عرض الوصفة النهائية" : "تحقق من الكميات",
            )
          : null,
      bottomNavigationBar: _selectedMedicines.isNotEmpty
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "الأدوية المختارة: ${_selectedMedicines.length}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "الإجمالي: $_totalSelectedItems عنصر", // ✅ استخدام الدالة الجديدة
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
import 'database_helper.dart';
import '../models/medicine_model.dart';
import '../models/dispense_record_model.dart';

class ReportOperations {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// ===============================
  /// جميع المصروفات
  /// ===============================
  Future<List<DispenseRecordModel>> getAllDispenses() async {
    final db = await _dbHelper.database;
    final result = await db.query('dispense_records', orderBy: 'date DESC');
    return result.map((e) => DispenseRecordModel.fromMap(e)).toList();
  }

  /// ===============================
  /// المصروفات حسب فترة زمنية (start, end)
  /// ===============================
  Future<List<DispenseRecordModel>> getDispensesByDateRange(String start, String end) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'dispense_records',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start, end],
      orderBy: 'date DESC',
    );
    return result.map((e) => DispenseRecordModel.fromMap(e)).toList();
  }

  /// ===============================
  /// المصروفات لكل دواء مع تجميع الكميات
  /// ===============================
  Future<List<Map<String, dynamic>>> getDispenseReport(String start, String end) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT m.name, m.form, SUM(d.quantity) as totalDispensed
      FROM dispense_records d
      INNER JOIN medicines m ON d.medicineId = m.id
      WHERE d.date BETWEEN ? AND ?
      GROUP BY m.id
      ORDER BY m.name ASC
    ''', [start, end]);
    return result;
  }

  /// ===============================
  /// المصروفات لكل مريض
  /// ===============================
  Future<List<Map<String, dynamic>>> getPatientDispense(String patientCode) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT m.name, m.form, d.quantity, d.date
      FROM dispense_records d
      INNER JOIN medicines m ON d.medicineId = m.id
      WHERE d.patientCode = ?
      ORDER BY d.date DESC
    ''', [patientCode]);
    return result;
  }

  /// ===============================
  /// الأدوية المتبقية في المخزون
  /// ===============================
  // تصحيح getRemainingQuantity
Future<int> getRemainingQuantity(int medicineId) async {
  final db = await _dbHelper.database;
  final result = await db.query(
    'medicines', 
    where: 'id = ?', 
    whereArgs: [medicineId]
  );
  if (result.isEmpty) return 0;
  return result.first['quantity'] as int;
}

// تصحيح getExpiringMedicines
Future<List<MedicineModel>> getExpiringMedicines({int days = 30}) async {
  final db = await _dbHelper.database;
  final limitDate = DateTime.now().add(Duration(days: days)).toString().substring(0, 10);
  final result = await db.query(
    'medicines',
    where: 'expiryDate <= ? AND expiryDate >= ?',
    whereArgs: [limitDate, DateTime.now().toString().substring(0, 10)],
  );
  return result.map((e) => MedicineModel.fromMap(e)).toList();
}
  /// ===============================
  /// المصروفات المجدولة حسب الشهر أو اليوم
  /// groupBy: 'month' أو 'day'
  /// ===============================
  Future<List<Map<String, dynamic>>> getAggregatedDispense({String groupBy = 'month'}) async {
    final db = await _dbHelper.database;

    String strftimePattern;
    if (groupBy == 'day') {
      strftimePattern = '%Y-%m-%d';
    } else {
      strftimePattern = '%Y-%m';
    }

    final result = await db.rawQuery('''
      SELECT strftime('$strftimePattern', date) as period, SUM(quantity) as total
      FROM dispense_records
      GROUP BY period
      ORDER BY period DESC
    ''');

    return result;
  }
}
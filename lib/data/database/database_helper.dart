import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Singleton
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async => _database ??= await _initDB();

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'inventory_app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

 Future<void> _onCreate(Database db, int version) async {
  await db.execute(_createPatientsTable);
  await db.execute(_createSupportersTable);
  await db.execute(_createMedicinesTable);
  await db.execute(_createDispenseRecordsTable);
  await db.execute(_createPrinterTable);
  
}

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // يمكن إضافة أي ترقيات مستقبلية هنا
  }

  // === إنشاء الجداول ===
  static const String _createPatientsTable = '''
    CREATE TABLE patients(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      code TEXT NOT NULL UNIQUE
    )
  ''';

  static const String _createSupportersTable = '''
    CREATE TABLE supporters(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE
    )
  ''';

  static const String _createMedicinesTable = '''
    CREATE TABLE medicines(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      barcode TEXT NOT NULL UNIQUE,
      form TEXT NOT NULL,
      strength TEXT,
      quantity INTEGER NOT NULL,
      supporterId INTEGER,
      expiryDate TEXT NOT NULL,
      FOREIGN KEY(supporterId) REFERENCES supporters(id)
    )
  ''';

  static const String _createDispenseRecordsTable = '''
    CREATE TABLE dispense_records(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      patientCode TEXT NOT NULL,
      medicineId INTEGER NOT NULL,
      quantity INTEGER NOT NULL,
      dispenseType TEXT NOT NULL DEFAULT 'علبة',
      date TEXT NOT NULL,
      supporterId INTEGER,
      FOREIGN KEY(medicineId) REFERENCES medicines(id)
    )
  ''';
  // جدول الطابعات
static const String _createPrinterTable = '''
  CREATE TABLE printers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    type TEXT NOT NULL,
    vendor_id TEXT,
    product_id TEXT,
    address TEXT,
    is_default INTEGER DEFAULT 0
  );
''';

    
}

// lib/data/models/dispense_record_model.dart
import '../../domain/entities/dispense_record.dart';

class DispenseRecordModel extends DispenseRecord {
  DispenseRecordModel({
    int? id,
    required String patientCode,
    required int medicineId,
           // ← أضفنا الباركود هنا
    required int quantity,
    required String dispenseType,
    required String date,
  }) : super(
          id: id,
          patientCode: patientCode,
          medicineId: medicineId,
              // ← تمريره للـ Entity
          quantity: quantity,
          dispenseType: dispenseType,
          date: date,
        );

  // من Map للSQLite
  factory DispenseRecordModel.fromMap(Map<String, dynamic> map) {
    return DispenseRecordModel(
      id: map['id'] as int?,
      patientCode: map['patientCode'] ?? '',
      medicineId: map['medicineId'] ?? 0,

      quantity: map['quantity'] ?? 0,
      dispenseType: map['dispenseType'] ?? 'علبة',
      date: map['date'] ?? '',
    );
  }

  // إلى Map للSQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'patientCode': patientCode,
      'medicineId': medicineId,
                     // ← نضيفه عند الحفظ
      'quantity': quantity,
      'dispenseType': dispenseType,
      'date': date,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  // من Entity
  factory DispenseRecordModel.fromEntity(DispenseRecord record) {
    return DispenseRecordModel(
      id: record.id,
      patientCode: record.patientCode,
      medicineId: record.medicineId,
                  // ← ننسخ الباركود
      quantity: record.quantity,
      dispenseType: record.dispenseType,
      date: record.date,
    );
  }

  // إلى Entity
  DispenseRecord toEntity() => DispenseRecord(
        id: id,
        patientCode: patientCode,
        medicineId: medicineId,
                         // ← نعيده مع الباركود
        quantity: quantity,
        dispenseType: dispenseType,
        date: date,
      );
}

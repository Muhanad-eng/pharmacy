// lib/data/models/patient_model.dart
import '../../domain/entities/patient.dart';

class PatientModel extends Patient {
  PatientModel({int? id, required String code}) : super(id: id, code: code);

  // من Map للSQLite
  factory PatientModel.fromMap(Map<String, dynamic> map) {
    return PatientModel(
      id: map['id'] as int?,
      code: map['code'] as String,
    );
  }

  // إلى Map للSQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{'code': code};
    if (id != null) map['id'] = id;
    return map;
  }

  // من Entity
  factory PatientModel.fromEntity(Patient patient) {
    return PatientModel(id: patient.id, code: patient.code);
  }

  // إلى Entity
  Patient toEntity() => Patient(id: id, code: code);
}

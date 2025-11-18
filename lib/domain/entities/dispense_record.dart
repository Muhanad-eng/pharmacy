import 'package:equatable/equatable.dart';

class DispenseRecord extends Equatable {
  final int? id;
  final String patientCode;
  final int medicineId;   // يمكن الإبقاء عليه أو استخدامه فقط كـ reference

  final int quantity;
  final String dispenseType; // حبة أو علبة
  final String date;

  const DispenseRecord({
    this.id,
    required this.patientCode,
    required this.medicineId,

    required this.quantity,
    required this.dispenseType,
    required this.date, int? supporterId,
  });

  DispenseRecord copyWith({
    int? id,
    String? patientCode,
    int? medicineId,
    String? barcode,             // أضفنا هنا
    int? quantity,
    String? dispenseType,
    String? date,
  }) {
    return DispenseRecord(
      id: id ?? this.id,
      patientCode: patientCode ?? this.patientCode,
      medicineId: medicineId ?? this.medicineId,
      
      quantity: quantity ?? this.quantity,
      dispenseType: dispenseType ?? this.dispenseType,
      date: date ?? this.date,
    );
  }

  @override
  List<Object?> get props => [
        id,
        patientCode,
        medicineId,
        quantity,
        dispenseType,
        date,
      ];
}

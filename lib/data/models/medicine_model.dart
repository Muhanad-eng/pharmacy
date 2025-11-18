import '../../domain/entities/medicine.dart';

class MedicineModel extends Medicine {
  MedicineModel({
    int? id,
    required String name,
    required String barcode,
    required String form,
    required String strength,     // إلزامي
    required int quantity,
    required int supporterId,     // إلزامي
    required String expiryDate,
  }) : super(
          id: id,
          name: name,
          barcode: barcode,
          form: form,
          strength: strength,
          quantity: quantity,
          supporterId: supporterId,
          expiryDate: expiryDate,
        );

  String get searchKey => '$name $form $strength';

  // من Map للSQLite
  factory MedicineModel.fromMap(Map<String, dynamic> map) {
    return MedicineModel(
      id: map['id'] as int?,
      name: map['name'] ?? '',
      barcode: map['barcode'] ?? '',
      form: map['form'] ?? '',
      strength: map['strength'] ?? '',      // إلزامي
      quantity: map['quantity'] ?? 0,
      supporterId: map['supporterId'] ?? 0, // إلزامي
      expiryDate: map['expiryDate'] ?? '',
    );
  }

  // إلى Map للSQLite
  Map<String, dynamic> toMap() {
    final map = {
      'name': name,
      'barcode': barcode,
      'form': form,
      'strength': strength,
      'quantity': quantity,
      'supporterId': supporterId,
      'expiryDate': expiryDate,
    };
    if (id != null) map['id'] = id!;
    return map;
  }

  // من Entity
  factory MedicineModel.fromEntity(Medicine med) {
    return MedicineModel(
      id: med.id,
      name: med.name,
      barcode: med.barcode,
      form: med.form,
      strength: med.strength,
      quantity: med.quantity,
      supporterId: med.supporterId,
      expiryDate: med.expiryDate,
    );
  }

  // إلى Entity
  Medicine toEntity() => Medicine(
        id: id,
        name: name,
        barcode: barcode,
        form: form,
        strength: strength,
        quantity: quantity,
        supporterId: supporterId,
        expiryDate: expiryDate,
      );
}

import 'package:equatable/equatable.dart';

class Medicine extends Equatable {
  final int? id;
  final String name;
  final String barcode;
  final String form;      
  final String strength;  // الآن إلزامي
  final int quantity;
  final int supporterId;  // الآن إلزامي
  final String expiryDate;

  const Medicine({
    this.id,
    required this.name,
    required this.barcode,
    required this.form,
    required this.strength,     // إلزامي
    required this.quantity,
    required this.supporterId,  // إلزامي
    required this.expiryDate,
  });

  String get searchKey => '$name $form $strength';

  Medicine copyWith({
    int? id,
    String? name,
    String? barcode,
    String? form,
    String? strength,
    int? quantity,
    int? supporterId,
    String? expiryDate,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      form: form ?? this.form,
      strength: strength ?? this.strength,
      quantity: quantity ?? this.quantity,
      supporterId: supporterId ?? this.supporterId,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        barcode,
        form,
        strength,
        quantity,
        supporterId,
        expiryDate,
      ];
}

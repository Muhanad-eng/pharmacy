// lib/domain/entities/patient.dart
import 'package:equatable/equatable.dart';

class Patient extends Equatable {
  final int? id;
  final String code;

  const Patient({this.id, required this.code});

  Patient copyWith({int? id, String? code}) {
    return Patient(
      id: id ?? this.id,
      code: code ?? this.code,
    );
  }

  @override
  List<Object?> get props => [id, code];
}

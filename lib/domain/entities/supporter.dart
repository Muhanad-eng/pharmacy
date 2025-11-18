// lib/domain/entities/supporter.dart
import 'package:equatable/equatable.dart';

class Supporter extends Equatable {
  final int? id;
  final String name;

  const Supporter({this.id, required this.name});

  Supporter copyWith({int? id, String? name}) {
    return Supporter(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  List<Object?> get props => [id, name];
}

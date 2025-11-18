// lib/data/models/supporter_model.dart
import '../../domain/entities/supporter.dart';

class SupporterModel extends Supporter {
  SupporterModel({int? id, required String name}) : super(id: id, name: name);

  factory SupporterModel.fromMap(Map<String, dynamic> map) {
    return SupporterModel(
      id: map['id'] as int?,
      name: map['name'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    final map =<String, dynamic> {'name': name};
    if (id != null) map['id'] = id;
    return map;
  }

  factory SupporterModel.fromEntity(Supporter supporter) {
    return SupporterModel(id: supporter.id, name: supporter.name);
  }

  Supporter toEntity() => Supporter(id: id, name: name);
}

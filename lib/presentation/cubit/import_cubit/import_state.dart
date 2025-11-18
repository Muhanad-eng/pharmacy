import 'package:equatable/equatable.dart';

abstract class ImportState extends Equatable {
  const ImportState();

  @override
  List<Object?> get props => [];
}

class ImportInitial extends ImportState {}

class ImportLoading extends ImportState {}

class ImportSuccess extends ImportState {
  final int importedCount;

  const ImportSuccess(this.importedCount);

  @override
  List<Object?> get props => [importedCount];
}

class ImportFailure extends ImportState {
  final String message;

  const ImportFailure(this.message);

  @override
  List<Object?> get props => [message];
}

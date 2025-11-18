import 'package:equatable/equatable.dart';

class BarcodeState extends Equatable {
  final List<String> scannedCodes;
  final bool isLoading;
  final String? errorMessage;

  const BarcodeState({
    this.scannedCodes = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  BarcodeState copyWith({
    List<String>? scannedCodes,
    bool? isLoading,
    String? errorMessage,
  }) {
    return BarcodeState(
      scannedCodes: scannedCodes ?? this.scannedCodes,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [scannedCodes, isLoading, errorMessage];
}

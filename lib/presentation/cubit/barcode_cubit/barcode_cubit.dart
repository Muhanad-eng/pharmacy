import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'barcode_state.dart';

class BarcodeCubit extends Cubit<BarcodeState> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  BarcodeCubit() : super(const BarcodeState());

  /// طلب صلاحية الكاميرا
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      return true;
    } else {
      emit(state.copyWith(errorMessage: "يرجى السماح بالوصول إلى الكاميرا"));
      return false;
    }
  }

  /// تشغيل صوت المسح
  Future<void> playBeep() async {
    try {
      await _audioPlayer.play(AssetSource('assets/sounds/beep.mp3'));
    } catch (_) {
      emit(state.copyWith(errorMessage: "تعذر تشغيل الصوت"));
    }
  }

  /// عند اكتشاف باركود جديد
  Future<void> addBarcode(String code, {bool allowMultiple = false}) async {
    if (state.scannedCodes.contains(code)) return;

    final updatedCodes = List<String>.from(state.scannedCodes)..add(code);
    emit(state.copyWith(scannedCodes: updatedCodes));

    await playBeep();

    if (!allowMultiple) {
      confirmScan();
    }
  }

  /// تأكيد المسح
  void confirmScan() {
    emit(state.copyWith(isLoading: true));
    Future.delayed(const Duration(milliseconds: 300), () {
      emit(state.copyWith(isLoading: false));
    });
  }

  /// إعادة تعيين الحالة
  void reset() {
    emit(const BarcodeState());
  }

  @override
  Future<void> close() {
    _audioPlayer.dispose();
    return super.close();
  }
}

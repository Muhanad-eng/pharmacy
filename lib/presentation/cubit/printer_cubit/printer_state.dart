
import 'package:pharmacy_app_new/domain/entities/printer.dart';

abstract class PrinterState {
  const PrinterState();
}

class PrinterInitial extends PrinterState {
  const PrinterInitial();
}

class PrinterLoading extends PrinterState {
  const PrinterLoading();
}

class PrinterLoaded extends PrinterState {
  final List<MyPrinterDevice> printers;
  final MyPrinterDevice? defaultPrinter;
  
  const PrinterLoaded(this.printers, {this.defaultPrinter});
}

class PrinterError extends PrinterState {
  final String message;
  const PrinterError(this.message);
}

class DefaultPrinterSet extends PrinterState {
  final MyPrinterDevice defaultPrinter;
  const DefaultPrinterSet(this.defaultPrinter);
}

class PrinterDeleted extends PrinterState {
  final int deletedPrinterId;
  const PrinterDeleted(this.deletedPrinterId);
}

// 🔥 جديد: حالة اكتشاف طابعات بلوتوث
class BluetoothPrintersDiscovered extends PrinterState {
  final List<MyPrinterDevice> discoveredPrinters;
  const BluetoothPrintersDiscovered(this.discoveredPrinters);
}

// 🔥 جديد: حالة اقتران بلوتوث
class BluetoothPrinterPairing extends PrinterState {
  final MyPrinterDevice printer;
  const BluetoothPrinterPairing(this.printer);
}

// 🔥 جديد: حالة اقتران ناجح
class BluetoothPrinterPaired extends PrinterState {
  final MyPrinterDevice printer;
  const BluetoothPrinterPaired(this.printer);
}
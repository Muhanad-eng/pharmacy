import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:audioplayers/audioplayers.dart';

class BarcodeScanScreen extends StatefulWidget {
  final bool allowMultiple;

  const BarcodeScanScreen({
    Key? key,
    this.allowMultiple = false,
  }) : super(key: key);

  @override
  State<BarcodeScanScreen> createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState extends State<BarcodeScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Set<String> _scannedCodes = {};
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeScanner();
  }

  void _initializeScanner() {
    // يمكن إضافة إعدادات إضافية للماسح هنا
  }

  Future<void> _playBeep() async {
    try {
      await _audioPlayer.play(AssetSource('assets/sounds/beep.mp3'));
    } catch (e) {
      debugPrint("خطأ في تشغيل الصوت: $e");
    }
  }

  void _handleBarcode(String code) async {
    if (_isProcessing || _scannedCodes.contains(code)) return;
    
    _isProcessing = true;
    
    // إضافة الكود
    _scannedCodes.add(code);
    
    try {
      await _playBeep();
    } catch (e) {
      debugPrint("خطأ في تشغيل الصوت: $e");
    }

    setState(() {});
    
    // تأخير لمنع المسح المتكرر للباركود نفسه
    await Future.delayed(const Duration(milliseconds: 1000));
    _isProcessing = false;

    // إذا كان المسح فردي، نعود فوراً
    if (!widget.allowMultiple && mounted) {
      Navigator.pop(context, [code]);
    }
  }

  void _finishScanning() {
    if (mounted) {
      Navigator.pop(context, _scannedCodes.toList());
    }
  }

  void _cancelScanning() {
    if (mounted) {
      Navigator.pop(context, []);
    }
  }

  void _toggleFlash() {
    _controller.toggleTorch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.allowMultiple ? "مسح عدة باركودات" : "امسح الباركود"),
        actions: [
          // زر فلاش
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: _toggleFlash,
            tooltip: 'فلاش',
          ),
          // زر الإلغاء
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _cancelScanning,
            tooltip: 'إلغاء',
          ),
          // زر الإنهاء للمسح المتعدد
          if (widget.allowMultiple && _scannedCodes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _finishScanning,
              tooltip: 'إنهاء المسح',
            ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              for (final barcode in capture.barcodes) {
                final code = barcode.rawValue;
                if (code != null && code.isNotEmpty) {
                  _handleBarcode(code);
                }
              }
            },
          ),
          
          // عرض الباركودات الممسوحة
          if (_scannedCodes.isNotEmpty)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "عدد الأكواد الممسوحة: ${_scannedCodes.length}",
                      style: const TextStyle(
                        color: Colors.white, 
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _scannedCodes.join('\n'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),

          // تعليمات الاستخدام
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.allowMultiple 
                    ? "امسح عدة باركودات ثم اضغط ✔ للإنهاء"
                    : "امسح باركود واحد وسيتم الإغلاق تلقائيًا",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // إطار المسح
          Positioned(
            top: MediaQuery.of(context).size.height * 0.2,
            left: MediaQuery.of(context).size.width * 0.1,
            right: MediaQuery.of(context).size.width * 0.1,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white.withOpacity(0.8),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),

      // زر الإنهاء في الأسفل للمسح المتعدد
      floatingActionButton: widget.allowMultiple && _scannedCodes.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _finishScanning,
              icon: const Icon(Icons.done),
              label: const Text("إنهاء"),
              backgroundColor: Colors.green,
            )
          : null,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
}
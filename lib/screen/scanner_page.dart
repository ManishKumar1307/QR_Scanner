import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/scanner_drawer.dart';
import '../widgets/scanner_overlay_painter.dart';
import '../utils/scan_utils.dart';
import '../utils/gallery_scan.dart';
import 'scan_history.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _isFlashOn = false;
  bool _isFrontCamera = false;
  bool _scanLocked = false;
  bool _hasCameraPermission = false;


  String? _lastScannedCode;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

Future<void> _initializeCamera() async {
  await Future.delayed(const Duration(milliseconds: 250));

  final status = await Permission.camera.request();
  if (!mounted) return;

  if (!status.isGranted) {
    setState(() => _hasCameraPermission = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status.isPermanentlyDenied
              ? 'Camera permission permanently denied. Enable it in Settings.'
              : 'Camera permission denied. Please allow camera access.',
        ),
        backgroundColor: Colors.red,
      ),
    );

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return;
  }

  setState(() => _hasCameraPermission = true);

  try {
    await cameraController.start();
  } catch (_) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Camera not available (busy / hardware issue)'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  void _toggleFlash() {
    setState(() => _isFlashOn = !_isFlashOn);
    cameraController.toggleTorch();
  }

  void _switchCamera() {
    setState(() => _isFrontCamera = !_isFrontCamera);
    cameraController.switchCamera();
  }

  Future<void> _handleScannedCode(String code) async {
    _lastScannedCode = code;

    // Save history
    final historyBox = Hive.box<ScanHistory>('scanHistory');
    historyBox.add(
      ScanHistory(
        code: code,
        scanTime: DateTime.now(),
        type: looksLikeUrl(code) ? 'URL' : 'Text',
      ),
    );

    final isUrl = looksLikeUrl(code);

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[850],
        title: const Text(
          'Scan Successful!',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Type: ${isUrl ? 'URL' : 'Text'}',
              style: const TextStyle(color: Colors.green),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                code,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
          if (isUrl)
            TextButton(
              onPressed: () async => openUrlSafely(context, code),
              child: const Text('Open URL',
                  style: TextStyle(color: Colors.deepPurple)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('OK', style: TextStyle(color: Colors.deepPurple)),
          ),
        ],
      ),
    );

    if (mounted) setState(() => _scanLocked = false);
    _lastScannedCode = null;
  }

  Future<void> _uploadFromGallery() async {
    if (_scanLocked) return;
    setState(() => _scanLocked = true);

    final code = await scanFromGallery(context);
    if (!mounted) return;

    if (code == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No QR/Barcode found. Try clearer image.')),
      );
      setState(() => _scanLocked = false);
      return;
    }

    await _handleScannedCode(code);
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[900],
      drawer: ScannerDrawer(onScanFromImage: _uploadFromGallery),
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            Expanded(child: _scannerView()),
            _bottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(Icons.more_vert, color: Colors.white, size: 28),
            style: IconButton.styleFrom(
              backgroundColor: Colors.deepPurple.withOpacity(0.2),
              padding: const EdgeInsets.all(12),
            ),
          ),
          const Text(
            'QR Scanner Pro',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            onPressed: () => _showSettingsSheet(),
            icon: const Icon(Icons.settings, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        color: Colors.grey[900],
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.flash_on, color: Colors.deepPurple),
              title: const Text('Flash', style: TextStyle(color: Colors.white)),
              trailing: Switch(
                value: _isFlashOn,
                onChanged: (_) => _toggleFlash(),
              ),
            ),
            ListTile(
              leading:
                  const Icon(Icons.camera_front, color: Colors.deepPurple),
              title: const Text('Front Camera',
                  style: TextStyle(color: Colors.white)),
              trailing: Switch(
                value: _isFrontCamera,
                onChanged: (_) => _switchCamera(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scannerView() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            MobileScanner(
              controller: cameraController,
              onDetect: (capture) {
                if (_scanLocked) return;

                for (final barcode in capture.barcodes) {
                  final value = barcode.rawValue;
                  if (value != null && value.isNotEmpty) {
                    if (_lastScannedCode != value) {
                      _scanLocked = true;
                      _handleScannedCode(value);
                      break;
                    }
                  }
                }
              },
              errorBuilder: (context, error, child) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.videocam_off,
                          size: 60, color: Colors.red),
                      const SizedBox(height: 20),
                      const Text('Camera Error',
                          style: TextStyle(color: Colors.white, fontSize: 18)),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _initializeCamera,
                        child: const Text('Retry Camera'),
                      ),
                    ],
                  ),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.deepPurple, width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: CustomPaint(painter: ScannerOverlayPainter()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomControls() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _toggleFlash,
            icon: Icon(
              _isFlashOn ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
              size: 30,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.deepPurple.withOpacity(0.3),
              padding: const EdgeInsets.all(15),
            ),
          ),
          IconButton(
            onPressed: _switchCamera,
            icon: const Icon(Icons.cameraswitch,
                color: Colors.white, size: 30),
            style: IconButton.styleFrom(
              backgroundColor: Colors.deepPurple.withOpacity(0.3),
              padding: const EdgeInsets.all(15),
            ),
          ),
          IconButton(
            onPressed: _uploadFromGallery,
            icon: const Icon(Icons.photo_library,
                color: Colors.white, size: 30),
            style: IconButton.styleFrom(
              backgroundColor: Colors.deepPurple.withOpacity(0.3),
              padding: const EdgeInsets.all(15),
            ),
          ),
        ],
      ),
    );
  }
}

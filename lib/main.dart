import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import './screen/scanner_page.dart';
import './screen/scan_history.dart';
import './screen/animated_splash.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ScanHistoryAdapter());
  await Hive.openBox<ScanHistory>('scanHistory');
  runApp(const QRScannerApp());
}

class QRScannerApp extends StatelessWidget {
  const QRScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR Scanner Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AnimatedSplash(),
    );
  }
}
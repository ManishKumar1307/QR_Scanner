import 'package:flutter/material.dart';
import 'package:qr_barcode_scanner/screen/about_page.dart';
import '../screen/history_page.dart';

class ScannerDrawer extends StatelessWidget {
  final VoidCallback onScanFromImage;

  const ScannerDrawer({
    super.key,
    required this.onScanFromImage,
  });

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'About',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'QR Scanner Pro is a fast, secure and offline-first QR & Barcode scanner.\n\n'
          '• Instant camera scanning\n'
          '• Scan from gallery images\n'
          '• Local scan history\n\n'
          'Version 1.0.0',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: Colors.deepPurple),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 280,
      backgroundColor: Colors.grey[900],
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          /// -------- PREMIUM HEADER (UNCHANGED) ----------
          Container(
            height: 180,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.deepPurple, Colors.purpleAccent],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.qr_code_scanner, size: 60, color: Colors.white),
                SizedBox(height: 10),
                Text(
                  'QR Scanner Pro',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Premium Scanning Experience',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          /// -------- MENU ----------
          ListTile(
            leading: const Icon(Icons.scanner, color: Colors.deepPurple),
            title: const Text(
              'Scan QR Code',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.photo, color: Colors.deepPurple),
            title: const Text(
              'Scan from Image',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pop(context);
              onScanFromImage();
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: Colors.deepPurple),
            title: const Text(
              'Scan History',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryPage(),
                ),
              );
            },
          ),

          /// ✅ ABOUT MENU ITEM (AFTER Scan History)
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.deepPurple),
            title: const Text(
              'About',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutPage()),
              );
            },
          ),

          /// -------- SUBTLE ABOUT (PREMIUM FOOTER) ----------
          const SizedBox(height: 40),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Opacity(
              opacity: 0.65,
              child: Column(
                children: const [
                  Text(
                    'QR Scanner Pro',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Fast • Secure • Offline',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      letterSpacing: 0.4,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

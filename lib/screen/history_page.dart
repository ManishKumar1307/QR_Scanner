import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'scan_history.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  /// ------------------------------
  /// SAFE URL OPENER (same as scanner page)
  /// ------------------------------
  Future<void> _openUrlFromHistory(BuildContext context, String text) async {
    final cleaned = text.trim();

    Uri? uri = Uri.tryParse(cleaned);

    // If missing "http://" add https:// automatically
    if (uri == null || uri.scheme.isEmpty) {
      uri = Uri.tryParse('https://$cleaned');
    }

    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid URL')),
      );
      return;
    }

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open URL')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Scan History',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () {
              Hive.box<ScanHistory>('scanHistory').clear();
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<ScanHistory>('scanHistory').listenable(),
        builder: (context, Box<ScanHistory> box, _) {
          final scans = box.values.toList().reversed.toList();

          if (scans.isEmpty) {
            return const Center(
              child: Text(
                'No scan history yet',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 18,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: scans.length,
            itemBuilder: (context, index) {
              final scan = scans[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
                ),
                child: ListTile(
                  leading: Icon(
                    scan.type == 'URL' ? Icons.link : Icons.text_fields,
                    color: Colors.deepPurple,
                    size: 30,
                  ),
                  title: Text(
                    scan.code,
                    style: const TextStyle(
                      color: Colors.white,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scan.type,
                        style: const TextStyle(
                          color: Colors.deepPurple,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        DateFormat('yyyy-MM-dd HH:mm:ss').format(scan.scanTime),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey,
                    size: 16,
                  ),

                  /// ------------------------------
                  /// ON TAP → SHOW DIALOG
                  /// ------------------------------
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Colors.grey[800],
                        title: const Text(
                          'Scan Details',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Type: ${scan.type}',
                              style: const TextStyle(color: Colors.green),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(scan.scanTime)}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 15),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[900],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: SelectableText(
                                scan.code,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),

                        /// ------------------------------
                        /// BUTTONS (Open URL works here)
                        /// ------------------------------
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'Close',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),

                          /// SHOW ONLY IF URL
                          if (scan.code.startsWith('http') ||
                              scan.code.contains('.'))
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                await _openUrlFromHistory(
                                    context, scan.code); // Open URL
                              },
                              child: const Text(
                                'Open URL',
                                style: TextStyle(color: Colors.deepPurple),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

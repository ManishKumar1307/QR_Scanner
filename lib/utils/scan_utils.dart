import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

bool looksLikeUrl(String text) {
  final t = text.trim().toLowerCase();
  if (t.startsWith('http://') || t.startsWith('https://')) return true;
  return t.contains('.') && !t.contains(' ') && t.length >= 4;
}

Future<void> openUrlSafely(BuildContext context, String text) async {
  final cleaned = text.trim();
  Uri? uri = Uri.tryParse(cleaned);

  if (uri == null || uri.scheme.isEmpty) {
    uri = Uri.tryParse('https://$cleaned');
  }

  if (uri == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Invalid URL')));
    return;
  }

  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Could not open URL')));
  }
}

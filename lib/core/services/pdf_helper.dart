import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Shared PDF utilities (Devanagari-safe font loading + cross-platform layout).
class PdfHelper {
  static Future<pw.ThemeData> buildTheme() async {
    pw.Font? regular;
    pw.Font? bold;

    try {
      regular = await PdfGoogleFonts.notoSansDevanagariRegular();
      bold = await PdfGoogleFonts.notoSansDevanagariBold();
    } catch (_) {
      regular = _loadSystemFont(bold: false);
      bold = _loadSystemFont(bold: true);
    }

    final baseFont = regular ?? pw.Font.helvetica();
    final boldFont = bold ?? regular ?? pw.Font.helveticaBold();
    return pw.ThemeData.withFont(
      base: baseFont,
      bold: boldFont,
    );
  }

  static pw.Font? _loadSystemFont({required bool bold}) {
    if (kIsWeb) return null;
    final candidates = Platform.isWindows
        ? (bold
            ? const [r'C:\Windows\Fonts\NirmalaB.ttf']
            : const [
                r'C:\Windows\Fonts\Nirmala.ttf',
                r'C:\Windows\Fonts\mangal.ttf',
              ])
        : Platform.isAndroid
            ? (bold
                ? const ['/system/fonts/NotoSansDevanagari-Bold.ttf']
                : const [
                    '/system/fonts/NotoSansDevanagari-Regular.ttf',
                    '/system/fonts/NotoSerifDevanagari-Regular.ttf',
                  ])
            : const <String>[];

    for (final path in candidates) {
      final file = File(path);
      if (file.existsSync()) {
        try {
          return pw.Font.ttf(file.readAsBytesSync().buffer.asByteData());
        } catch (_) {
          // Try next candidate
        }
      }
    }
    return null;
  }
}

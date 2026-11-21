import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:pdf/widgets.dart' as pw;

/// Shape Sinhala with Flutter rather than the PDF library's Latin font engine.
/// The PDF retains its existing page/table layout; Sinhala text is embedded as
/// high-resolution transparent images, using the device's Sinhala font fallback.
Future<pw.Widget> localizedPdfText(
  String text, {
  required ui.Locale locale,
  double fontSize = 12,
  double maxWidth = 499,
  bool bold = false,
  pw.TextAlign align = pw.TextAlign.left,
}) async {
  if (locale.languageCode != 'si') {
    return pw.Text(
      text,
      textAlign: align,
      style: pw.TextStyle(
        fontSize: fontSize,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
    );
  }
  if (text.isEmpty) return pw.SizedBox();
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: const Color(0xFF000000),
        fontSize: fontSize,
        fontFamily: 'Roboto',
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        fontFamilyFallback: const ['Noto Sans Sinhala', 'Nirmala UI'],
      ),
    ),
    textDirection: TextDirection.ltr,
    locale: locale,
  )..layout(maxWidth: maxWidth);
  const scale = 3.0;
  final width = painter.width.ceilToDouble().clamp(1.0, maxWidth);
  final height = painter.height.ceilToDouble() + 2;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  painter.paint(canvas, Offset.zero);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (width * scale).ceil(),
    (height * scale).ceil(),
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  painter.dispose();
  return pw.Align(
    alignment: align == pw.TextAlign.right
        ? pw.Alignment.centerRight
        : pw.Alignment.centerLeft,
    child: pw.Image(
      pw.MemoryImage(Uint8List.sublistView(png!)),
      width: width,
      height: height,
    ),
  );
}

Future<Uint8List> localizedTextPdf(
  List<String> lines, {
  required ui.Locale locale,
}) async {
  final content = <pw.Widget>[];
  for (final line in lines) {
    content.add(
      line.isEmpty
          ? pw.SizedBox(height: 16)
          : await localizedPdfText(line, locale: locale),
    );
  }
  final document = pw.Document()
    ..addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.fromLTRB(48, 52, 48, 36),
        build: (_) => content,
      ),
    );
  return document.save();
}

import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' show Locale;
import 'package:smart_gebere/core/export/localized_pdf.dart';
import 'finance_file_stub.dart' if (dart.library.io) 'finance_file_native.dart';

Future<bool> saveFinanceFile(
  String name,
  List<int> bytes, {
  String dialogTitle = 'Export GreenPlan report',
}) async {
  final path = await FilePicker.platform.saveFile(
    dialogTitle: dialogTitle,
    fileName: name,
    type: FileType.custom,
    allowedExtensions: [name.split('.').last],
    bytes: Uint8List.fromList(bytes),
  );
  if (kIsWeb) return true; // Web starts a browser download and returns no path.
  if (path == null) return false;
  await writeDesktopExport(path, Uint8List.fromList(bytes));
  return true;
}

String csvCell(Object? value) =>
    '"${(value ?? '').toString().replaceAll('"', '""')}"';

Future<List<int>> financeLocalizedPdf(
  List<String> lines,
  Locale locale,
) async =>
    locale.languageCode == 'si'
        ? localizedTextPdf(lines, locale: locale)
        : financePdf(lines);

/// Small standards-compliant text PDF, with pagination and escaped text.
List<int> financePdf(List<String> lines) {
  final pages = <List<String>>[];
  for (var i = 0; i < lines.length; i += 44) {
    pages.add(lines.sublist(i, (i + 44).clamp(0, lines.length)));
  }
  if (pages.isEmpty) pages.add(['GreenPlan']);
  final objects = <String>[
    '',
    '',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  final pageIds = <int>[];
  for (final page in pages) {
    final pageId = objects.length + 1, streamId = pageId + 1;
    pageIds.add(pageId);
    final content = StringBuffer('BT /F1 12 Tf 48 790 Td 16 TL\n');
    for (final line in page) {
      final safe = line
          .replaceAll(RegExp(r'[^\x20-\x7E]'), '?')
          .replaceAll(r'\', r'\\')
          .replaceAll('(', r'\(')
          .replaceAll(')', r'\)');
      content.writeln('($safe) Tj T*');
    }
    content.write('ET');
    objects
      ..add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R >> >> /Contents $streamId 0 R >>',
      )
      ..add(
        '<< /Length ${ascii.encode(content.toString()).length} >>\nstream\n$content\nendstream',
      );
  }
  objects[0] = '<< /Type /Catalog /Pages 2 0 R >>';
  objects[1] =
      '<< /Type /Pages /Kids [${pageIds.map((id) => '$id 0 R').join(' ')}] /Count ${pages.length} >>';
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[0];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final offset in offsets.skip(1)) {
    out.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  out.write(
    'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF',
  );
  return ascii.encode(out.toString());
}

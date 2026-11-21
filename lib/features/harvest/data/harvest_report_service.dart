import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Locale;
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:smart_gebere/core/export/localized_pdf.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'harvest_models.dart';

class HarvestReportService {
  static Future<void> shareHarvests(
    List<Harvest> harvests, {
    String? title,
    AppLocalizations? localizations,
  }) async {
    await Printing.sharePdf(
      bytes: await buildReport(
        harvests,
        title: title,
        localizations: localizations,
      ),
      filename: 'greenplan-harvest-report.pdf',
    );
  }

  static Future<Uint8List> buildReport(
    List<Harvest> harvests, {
    String? title,
    AppLocalizations? localizations,
  }) async {
    final l10n = localizations ?? AppLocalizations(const Locale('en'));
    final document = pw.Document();
    final dateFormat = DateFormat.yMMMd(l10n.locale.languageCode);
    final totalWeight =
        harvests.fold<double>(0, (total, harvest) => total + harvest.weightKg);
    final totalValue = harvests.fold<double>(
      0,
      (total, harvest) => total + harvest.totalValue,
    );
    Future<pw.Widget> text(
      String value, {
      double size = 12,
      bool bold = false,
      double width = 499,
    }) =>
        localizedPdfText(
          value,
          locale: l10n.locale,
          fontSize: size,
          bold: bold,
          maxWidth: width,
        );
    final heading = await text(
      title ?? l10n.message('exportHarvestReport'),
      size: 18,
      bold: true,
    );
    final generated = await text(
      l10n.message('exportGenerated', {
        'date': dateFormat.format(DateTime.now()),
      }),
    );
    final summary = await text(
      l10n.message('exportHarvestSummary', {
        'count': harvests.length,
        'weight': totalWeight.toStringAsFixed(1),
        'value':
            totalValue > 0 ? ' • Rs. ${totalValue.toStringAsFixed(2)}' : '',
      }),
    );
    const widths = [80.0, 80.0, 70.0, 65.0, 95.0, 90.0];
    final headers = <pw.Widget>[];
    for (final label in [
      'Date',
      'Crop',
      'Plot',
      'Weight',
      'Quality',
      'Notes',
    ]) {
      headers.add(
        await text(
          l10n.catalogText(label),
          size: 9,
          bold: true,
          width: widths[headers.length] - 10,
        ),
      );
    }
    final data = <List<pw.Widget>>[];
    for (final harvest in harvests) {
      final row = <pw.Widget>[];
      for (final value in [
        dateFormat.format(harvest.dateTime),
        harvest.cropType,
        harvest.plotName,
        '${harvest.weightKg.toStringAsFixed(1)} kg',
        l10n.catalogText(harvest.quality),
        harvest.notes,
      ]) {
        row.add(await text(value, size: 9, width: widths[row.length] - 10));
      }
      data.add(row);
    }
    document.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, child: heading),
          generated,
          pw.SizedBox(height: 12),
          summary,
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: data,
            columnWidths: {
              for (var i = 0; i < headers.length; i++)
                i: pw.FixedColumnWidth(widths[i]),
            },
            headerStyle: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
    return document.save();
  }
}

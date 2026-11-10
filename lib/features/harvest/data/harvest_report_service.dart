import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'harvest_models.dart';

class HarvestReportService {
  static Future<void> shareHarvests(
    List<Harvest> harvests, {
    String title = 'Harvest report',
  }) async {
    final document = pw.Document();
    final dateFormat = DateFormat.yMMMd();
    final totalWeight =
        harvests.fold<double>(0, (total, harvest) => total + harvest.weightKg);
    final totalValue = harvests.fold<double>(
      0,
      (total, harvest) => total + harvest.totalValue,
    );
    document.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, child: pw.Text(title)),
          pw.Text('Generated ${dateFormat.format(DateTime.now())}'),
          pw.SizedBox(height: 12),
          pw.Text(
            '${harvests.length} harvests • ${totalWeight.toStringAsFixed(1)} kg'
            '${totalValue > 0 ? ' • Rs. ${totalValue.toStringAsFixed(2)}' : ''}',
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Date',
              'Crop',
              'Plot',
              'Weight',
              'Quality',
              'Notes',
            ],
            data: harvests
                .map(
                  (harvest) => [
                    dateFormat.format(harvest.dateTime),
                    harvest.cropType,
                    harvest.plotName,
                    '${harvest.weightKg.toStringAsFixed(1)} kg',
                    harvest.quality,
                    harvest.notes,
                  ],
                )
                .toList(),
            headerStyle: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
    await Printing.sharePdf(
      bytes: await document.save(),
      filename: 'greenplan-harvest-report.pdf',
    );
  }
}

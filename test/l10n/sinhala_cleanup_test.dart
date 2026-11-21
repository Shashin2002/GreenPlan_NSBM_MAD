import 'dart:convert';
import 'dart:io';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:printing/src/interface.dart';
import 'package:smart_gebere/features/bill_of_materials/bill_of_materials_page.dart';
import 'package:smart_gebere/features/finance/finance_export.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/data/harvest_report_service.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/country_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final si = AppLocalizations(const Locale('si', 'LK'));
  final en = AppLocalizations(const Locale('en'));

  test('all picker countries have Sinhala display names without changing data',
      () {
    final picker = SinhalaCountryLocalizations(const Locale('si', 'LK'));
    for (final country in CountryService().getAll()) {
      final before = jsonEncode(country.toJson());
      expect(
        si.countryName(country.countryCode, country.name),
        matches(RegExp(r'[\u0D80-\u0DFF]')),
      );
      expect(
        picker.countryName(countryCode: country.countryCode),
        si.countryName(country.countryCode, country.name),
      );
      expect(en.countryName(country.countryCode, country.name), country.name);
      expect(jsonEncode(country.toJson()), before);
    }
    expect(si.countryName('unknown', 'External country'), 'External country');
  });

  testWidgets(
      'Sinhala country picker searches display names and returns ISO data',
      (tester) async {
    Country? selected;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('si', 'LK'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          SinhalaCountryLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showCountryPicker(
                context: context,
                onSelect: (country) => selected = country,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ශ්‍රී ලංකාව');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ශ්‍රී ලංකාව').last);
    await tester.pumpAndSettle();
    expect(selected?.countryCode, 'LK');
    expect(selected?.name, 'Sri Lanka');
    expect(selected?.phoneCode, '94');
    expect(tester.takeException(), isNull);
  });

  test('feeding counters handle zero singular and plural in both languages',
      () {
    expect(en.feedingCount(0), '0 feedings');
    expect(en.feedingCount(1), '1 feeding');
    expect(en.feedingCount(2), '2 feedings');
    for (final count in [0, 1, 2, 123]) {
      expect(si.feedingCount(count), contains('$count'));
      expect(si.feedingCount(count), isNot(contains('feeding')));
    }
  });

  testWidgets('Sinhala PDF exports render Unicode and preserve harvest data',
      (tester) async {
    await tester.runAsync(() async {
      await initializeDateFormatting('si');
      const previews = bool.fromEnvironment('GREENPLAN_EXPORT_PREVIEWS');
      if (previews) {
        final latin = File('C:/Windows/Fonts/arial.ttf');
        if (latin.existsSync()) {
          final loader = FontLoader('Roboto')
            ..addFont(
              Future.value(ByteData.sublistView(await latin.readAsBytes())),
            );
          await loader.load();
        }
        // Optional workstation-only font for reviewing generated test PDFs.
        final font = File('C:/Windows/Fonts/Nirmala.ttc');
        if (font.existsSync()) {
          final loader = FontLoader('Nirmala UI')
            ..addFont(
              Future.value(ByteData.sublistView(await font.readAsBytes())),
            );
          await loader.load();
        }
      }
      final harvest = Harvest.fromMap('unchanged-id', {
        'userId': 'owner-a',
        'cropType': 'Farmer crop / තක්කාලි',
        'plotName': 'Plot A',
        'weightKg': 12.5,
        'quality': 'Good',
        'notes': 'Farmer notes / ගොවියාගේ සටහන්',
        'dateTime': DateTime(2026, 11, 16),
      });
      final before = harvest.toMap();
      final report =
          await HarvestReportService.buildReport([harvest], localizations: si);
      final finance = await financeLocalizedPdf(
        [
          si.message('exportCostAnalysis'),
          si.message('exportGenerated', {'date': '2026-11-16'}),
          si.message('exportPlanningDisclaimer'),
          'Farmer crop / තක්කාලි - Rs. 12,500.00',
          ...List.generate(60, (i) => '${si.feedingCount(i)} • 12.5 kg'),
        ],
        si.locale,
      );
      for (final bytes in [report, finance]) {
        final source = latin1.decode(bytes);
        expect(source, startsWith('%PDF-'));
        expect(source, matches(RegExp(r'/Subtype\s*/Image')));
      }
      expect(harvest.toMap(), before);
      expect(csvCell('Farmer, "තක්කාලි"'), '"Farmer, ""තක්කාලි"""');
      if (previews) {
        final output = Directory('build/i18n-audit/cleanup/previews')
          ..createSync(recursive: true);
        File('${output.path}/harvest-si.pdf').writeAsBytesSync(report);
        File('${output.path}/finance-si.pdf').writeAsBytesSync(finance);
      }
    });
  });

  testWidgets(
      'bill of materials exports Sinhala through the existing print action',
      (tester) async {
    final original = PrintingPlatform.instance;
    final capture = _CapturePrinting();
    PrintingPlatform.instance = capture;
    addTearDown(() => PrintingPlatform.instance = original);
    await tester.pumpWidget(
      MaterialApp(
        locale: si.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const BillOfMaterialsPage(),
      ),
    );
    await tester.pumpAndSettle();
    final action = find.text(si.message('uiSaveAsPDF'));
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(action);
      // Printing's callback returns bytes without opening native UI in this test.
      for (var i = 0; i < 500 && capture.bytes == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect(capture.name, 'greenplan-bill-of-materials.pdf');
    expect(capture.bytes, isNotNull);
    expect(
      latin1.decode(capture.bytes!),
      matches(RegExp(r'/Subtype\s*/Image')),
    );
    expect(tester.takeException(), isNull);
    if (const bool.fromEnvironment('GREENPLAN_EXPORT_PREVIEWS')) {
      File('build/i18n-audit/cleanup/previews/bom-si.pdf')
          .writeAsBytesSync(capture.bytes!);
    }
  });
}

class _CapturePrinting extends PrintingPlatform {
  Uint8List? bytes;
  String? name;

  @override
  Future<bool> layoutPdf(
    Printer? printer,
    LayoutCallback onLayout,
    String name,
    PdfPageFormat format,
    bool dynamicLayout,
    bool usePrinterSettings,
    OutputType outputType,
    bool forceCustomPrintPaper,
    bool windowsModernDialog,
  ) async {
    this.name = name;
    bytes = await onLayout(format);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

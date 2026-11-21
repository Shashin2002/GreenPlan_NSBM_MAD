import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smart_gebere/core/export/localized_pdf.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

/// Bill of Materials screen for the greenhouse designer flow.
///
/// Open with: `Navigator.of(context).push(MaterialPageRoute(
///   builder: (_) => const BillOfMaterialsPage(),
/// ));`
class BillOfMaterialsPage extends StatefulWidget {
  const BillOfMaterialsPage({super.key});

  @override
  State<BillOfMaterialsPage> createState() => _BillOfMaterialsPageState();
}

class _BillOfMaterialsPageState extends State<BillOfMaterialsPage> {
  static const _green = Color(0xFF176B45);
  static const _darkGreen = Color(0xFF124B35);
  static const _cream = Color(0xFFFFF4E5);
  static const _ink = Color(0xFF202923);

  final List<_BomSection> _sections = [
    _BomSection(
      title: 'Structure & Covering',
      icon: Icons.home_work_outlined,
      items: [
        _BomItem(
          'GI frame pipes',
          '32 mm • 6 m • 16 lengths',
          54000,
          Icons.straighten,
        ),
        _BomItem(
          'UV polythene 200μ',
          '96 m² • 1 roll (12m × 8m)',
          42000,
          Icons.wb_sunny_outlined,
        ),
        _BomItem(
          'Shade net 50%',
          '42 m² • 1 roll (6m × 8m)',
          18000,
          Icons.grid_4x4,
        ),
        _BomItem(
          'Fittings & clips',
          'Brackets, bolts, tension wire',
          12000,
          Icons.build_outlined,
        ),
      ],
    ),
    _BomSection(
      title: 'Irrigation System',
      icon: Icons.water_drop_outlined,
      items: [
        _BomItem('Main PVC pipes', '25 mm • 18 m • 2 lines', 9000, Icons.water),
        _BomItem('Drip laterals', '16 mm × 12 rows', 8000, Icons.linear_scale),
        _BomItem('Emitters (2 L/h)', '288 units + spares', 6500, Icons.opacity),
        _BomItem(
          'Fittings & valves',
          'Elbows, tees, taps, filter',
          4500,
          Icons.tune,
        ),
      ],
    ),
    _BomSection(
      title: 'Growing Setup',
      icon: Icons.grass_outlined,
      items: [
        _BomItem(
          'Grow bags (30 cm)',
          '288 units • 10% buffer',
          18000,
          Icons.shopping_bag_outlined,
        ),
        _BomItem(
          'Coco peat substrate',
          '1.4 m³ • 5 blocks',
          9000,
          Icons.eco_outlined,
        ),
        _BomItem(
          'Tomato seedlings',
          '336 plants (incl. 10% loss)',
          5000,
          Icons.local_florist_outlined,
        ),
      ],
    ),
  ];

  double get totalEstimatedCost => _sections
      .expand((section) => section.items)
      .fold(0, (total, item) => total + item.price);

  String _money(num value) {
    final digits = value.round().toString();
    final grouped = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return 'Rs. $grouped';
  }

  Future<Uint8List> _buildPdf(PdfPageFormat format) async {
    final l10n = AppLocalizations.of(context);
    Future<pw.Widget> pdfCell(
      String text, {
      bool bold = false,
      pw.TextAlign align = pw.TextAlign.left,
    }) async {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: await localizedPdfText(
          l10n.catalogText(text),
          locale: l10n.locale,
          maxWidth: 120,
          fontSize: 9,
          bold: bold,
          align: align,
        ),
      );
    }

    final document = pw.Document();
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFEAF4EC)),
        children: [
          await pdfCell('Material', bold: true),
          await pdfCell('Specification', bold: true),
          await pdfCell(
            'Estimated price',
            bold: true,
            align: pw.TextAlign.right,
          ),
        ],
      ),
    ];

    for (final section in _sections) {
      rows.add(
        pw.TableRow(
          decoration:
              const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF3F6F2)),
          children: [
            await pdfCell(section.title, bold: true),
            await pdfCell(''),
            await pdfCell(
              _money(
                section.items.fold<double>(0, (sum, item) => sum + item.price),
              ),
              bold: true,
              align: pw.TextAlign.right,
            ),
          ],
        ),
      );
      for (final item in section.items) {
        rows.add(
          pw.TableRow(
            children: [
              await pdfCell(item.name),
              await pdfCell(item.detail),
              await pdfCell(_money(item.price), align: pw.TextAlign.right),
            ],
          ),
        );
      }
    }

    final heading = await localizedPdfText(
      l10n.message('exportBomTitle'),
      locale: l10n.locale,
      fontSize: 20,
      bold: true,
    );
    final dimensions = await localizedPdfText(
      l10n.message('exportBomSize'),
      locale: l10n.locale,
      fontSize: 10,
    );
    final total = await localizedPdfText(
      l10n.message(
        'exportEstimatedTotal',
        {'value': _money(totalEstimatedCost)},
      ),
      locale: l10n.locale,
      fontSize: 14,
      bold: true,
      align: pw.TextAlign.right,
    );
    final prices = await localizedPdfText(
      l10n.message('exportEstimatedPrices'),
      locale: l10n.locale,
      fontSize: 9,
      align: pw.TextAlign.right,
    );
    document.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          heading,
          pw.SizedBox(height: 4),
          dimensions,
          pw.SizedBox(height: 18),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: .5),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.2),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(),
            },
            children: rows,
          ),
          pw.SizedBox(height: 16),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: total,
          ),
          pw.SizedBox(height: 5),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: prices,
          ),
        ],
      ),
    );
    return document.save();
  }

  Future<void> _saveAsPdf() async {
    try {
      await Printing.layoutPdf(
        name: 'greenplan-bill-of-materials.pdf',
        onLayout: _buildPdf,
      );
    } catch (error) {
      if (mounted) {
        _message(
          AppLocalizations.of(context)
              .message('uiCouldNotOpenThePDFPrintDialog', {'value0': error}),
        );
      }
    }
  }

  Future<void> _shareList() async {
    final l10n = AppLocalizations.of(context);
    final buffer = StringBuffer()
      ..writeln(l10n.message('exportBomTitle'))
      ..writeln(l10n.message('exportBomSize'))
      ..writeln();
    for (final section in _sections) {
      buffer.writeln(
        '${l10n.catalogText(section.title)} — ${_money(section.items.fold<double>(0, (sum, item) => sum + item.price))}',
      );
      for (final item in section.items) {
        buffer.writeln(
          '• ${l10n.catalogText(item.name)} (${l10n.catalogText(item.detail)}): ${_money(item.price)}',
        );
      }
      buffer.writeln();
    }
    buffer.writeln(
      l10n.message(
        'exportEstimatedTotal',
        {'value': _money(totalEstimatedCost)},
      ),
    );
    buffer.writeln(l10n.message('exportEstimatedPrices'));

    try {
      final box = context.findRenderObject() as RenderBox?;
      await Share.share(
        buffer.toString(),
        subject: l10n.message('exportBomTitle'),
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
    } catch (error) {
      if (mounted) {
        _message(
          AppLocalizations.of(context)
              .message('uiCouldNotOpenTheShareSheet', {'value0': error}),
        );
      }
    }
  }

  Future<void> _editPrice(_BomItem item) async {
    final controller =
        TextEditingController(text: item.price.round().toString());
    final formKey = GlobalKey<FormState>();
    final updatedPrice = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppLocalizations.of(context).message(
            'uiEditPrice',
            {'value0': AppLocalizations.of(context).catalogText(item.name)},
          ),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText:
                  AppLocalizations.of(context).message('uiEstimatedPrice'),
              prefixText: 'Rs. ',
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              final parsed =
                  double.tryParse((value ?? '').replaceAll(',', '').trim());
              if (parsed == null || parsed < 0) {
                return AppLocalizations.of(context)
                    .message('uiEnterAValidAmount');
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(
                  dialogContext,
                  double.parse(controller.text.replaceAll(',', '').trim()),
                );
              }
            },
            child: Text(AppLocalizations.of(context).message('uiSavePrice')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updatedPrice != null && mounted) {
      setState(() => item.price = updatedPrice);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8F5),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: AppLocalizations.of(context).message('uiBackToDesign'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const Icon(Icons.eco, color: _green, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).message('uiBillOfMaterials'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).message('uiMTunnelM'),
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip:
                AppLocalizations.of(context).message('uiExportBillOfMaterials'),
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => _message(
              AppLocalizations.of(context)
                  .message('uiExportIsReadyToConnectToYourPDFWorkflow'),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: [
            _buildSummary(),
            const SizedBox(height: 22),
            for (final section in _sections) ...[
              _buildSection(section),
              const SizedBox(height: 16),
            ],
            _buildSuppliersCard(),
            const SizedBox(height: 12),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _darkGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).message('uiESTIMATEDTOTAL'),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(
              _money(totalEstimatedCost),
              key: ValueKey(totalEstimatedCost),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context)
                .message('uiLineItemsSuppliersSuggested'),
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _summaryChip(
                AppLocalizations.of(context).message('uiWithinBudget'),
              ),
              _summaryChip('12 × 6 m'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryChip(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _buildSection(_BomSection section) {
    final sectionTotal =
        section.items.fold<double>(0, (sum, item) => sum + item.price);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 9),
          child: Row(
            children: [
              Icon(section.icon, color: _green, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).inlineText(section.title),
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                _money(sectionTotal),
                style: const TextStyle(
                  color: _green,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8ECE7)),
          ),
          child: Column(
            children: [
              for (var index = 0; index < section.items.length; index++) ...[
                _buildItem(section.items[index]),
                if (index != section.items.length - 1)
                  const Divider(height: 1, indent: 62, endIndent: 14),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItem(_BomItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4EC),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(item.icon, color: _green, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).catalogText(item.name),
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  AppLocalizations.of(context).catalogText(item.detail),
                  style: const TextStyle(color: Colors.black54, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => _editPrice(item),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
                  child: Text(
                    _money(item.price),
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.dotted,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).message('uiEst'),
                    style: const TextStyle(color: Colors.black45, fontSize: 10),
                  ),
                  Tooltip(
                    message: AppLocalizations.of(context)
                        .message('uiEstimatedMarketAverageTapThePriceToEdit'),
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints(minWidth: 24, minHeight: 24),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.info_outline,
                        size: 14,
                        color: Colors.black45,
                      ),
                      onPressed: () => _message(
                        AppLocalizations.of(context).message(
                          'uiEstimatedMarketAverageTapThePriceToEdit',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuppliersCard() {
    return Material(
      color: _cream,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _message(
          AppLocalizations.of(context)
              .message('uiSupplierContactsAndPricesWillAppearHere'),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                color: Color(0xFF9A5B18),
                size: 23,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)
                          .message('uiSuggestedSuppliers'),
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      AppLocalizations.of(context).message(
                        'uiNearbyShopsCanSupplyTheseMaterialsWithinKmTap',
                      ),
                      style: const TextStyle(
                        color: Color(0xFF65594B),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              const Icon(Icons.chevron_right, color: Color(0xFF9A5B18)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saveAsPdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label:
                      Text(AppLocalizations.of(context).message('uiSaveAsPDF')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _green,
                    side: const BorderSide(color: _green),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _shareList,
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label:
                      Text(AppLocalizations.of(context).message('uiShareList')),
                  style: FilledButton.styleFrom(
                    backgroundColor: _darkGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BomSection {
  const _BomSection({
    required this.title,
    required this.icon,
    required this.items,
  });
  final String title;
  final IconData icon;
  final List<_BomItem> items;
}

class _BomItem {
  _BomItem(this.name, this.detail, this.price, this.icon);
  final String name;
  final String detail;
  double price;
  final IconData icon;
}

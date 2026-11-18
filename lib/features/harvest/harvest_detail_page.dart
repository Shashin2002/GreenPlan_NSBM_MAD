import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

import 'data/harvest_models.dart';
import 'data/harvest_report_service.dart';
import 'data/harvest_repository.dart';
import 'harvest_ui.dart';
import 'log_harvest_page.dart';

class HarvestDetailPage extends StatelessWidget {
  const HarvestDetailPage({super.key, this.harvest, this.harvestId});

  final Harvest? harvest;
  final String? harvestId;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: HarvestUi.backgroundTop,
        body: HarvestPageBackground(
          child: SafeArea(
            bottom: false,
            child: StreamBuilder<List<Harvest>>(
              stream: HarvestRepository.instance.watchHarvests(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _state('Could not load harvest: ${snapshot.error}');
                }
                final records = snapshot.data;
                if (records == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final id = harvest?.id ?? harvestId;
                final current = id == null
                    ? harvest
                    : records.where((item) => item.id == id).firstOrNull ??
                        harvest;
                if (current == null) {
                  return _state(
                    'This harvest is no longer available.',
                    action: TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(
                        AppLocalizations.of(context)
                            .inlineText('Back to calendar'),
                      ),
                    ),
                  );
                }
                return _detail(context, current, records);
              },
            ),
          ),
        ),
      );

  Widget _state(String message, {Widget? action}) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              if (action != null) action,
            ],
          ),
        ),
      );

  Widget _detail(
    BuildContext context,
    Harvest record,
    List<Harvest> records,
  ) {
    final salesStream = HarvestRepository.instance.watchSales();
    final buyersStream = HarvestRepository.instance.watchBuyers();
    return StreamBuilder<List<HarvestSale>>(
      stream: salesStream,
      builder: (context, salesSnapshot) => StreamBuilder<List<HarvestBuyer>>(
        stream: buyersStream,
        builder: (context, buyersSnapshot) {
          if (salesSnapshot.hasError || buyersSnapshot.hasError) {
            return _state(
              'Could not load sale details: '
              '${salesSnapshot.error ?? buyersSnapshot.error}',
            );
          }
          final sales = (salesSnapshot.data ?? [])
              .where((sale) => sale.harvestId == record.id)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));
          final buyers = buyersSnapshot.data ?? [];
          final totalSold =
              sales.fold<double>(0, (total, sale) => total + sale.weightKg);
          final latestBuyerId = record.buyerId ?? sales.firstOrNull?.buyerId;
          final buyer =
              buyers.where((item) => item.id == latestBuyerId).firstOrNull;
          final totalRevenue = sales.fold<double>(
            0,
            (total, sale) => total + sale.total,
          );
          final related = records
              .where(
                (item) =>
                    item.sameGrowingSource(record) && item.id != record.id,
              )
              .toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              HarvestAppHeader(
                title: 'Harvest Detail',
                subtitle:
                    '${DateFormat.yMMMd().format(record.dateTime)} • ${DateFormat.jm().format(record.dateTime)}',
                onBack: () => Navigator.of(context).maybePop(),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HarvestCircleButton(
                      icon: Icons.ios_share_rounded,
                      onPressed: () => _shareReport(context, record),
                    ),
                    PopupMenuButton<String>(
                      tooltip: AppLocalizations.of(context)
                          .inlineText('Harvest actions'),
                      onSelected: (action) {
                        if (action == 'delete') _deleteHarvest(context, record);
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            AppLocalizations.of(context)
                                .inlineText('Delete harvest'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _hero(context, record, totalSold, buyer, totalRevenue),
                    const SizedBox(height: 16),
                    _statsGrid(record),
                    const SizedBox(height: 20),
                    _photosSection(context, record.photoUrls),
                    const SizedBox(height: 20),
                    _notesSection(context, record),
                    const SizedBox(height: 20),
                    _comparisonSection(context, related, record),
                    const SizedBox(height: 20),
                    _saleSection(context, record, sales, buyers),
                    const SizedBox(height: 16),
                    _actions(context, record),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _hero(
    BuildContext context,
    Harvest record,
    double totalSold,
    HarvestBuyer? buyer,
    double totalRevenue,
  ) {
    final value = totalRevenue > 0
        ? totalRevenue
        : record.totalValue > 0
            ? record.totalValue
            : record.pricePerKg * record.weightKg;
    return HarvestHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HarvestSmallCaps(
            '${record.plotName.isEmpty ? 'PLOT' : record.plotName.toUpperCase()} • '
            '${record.displayCropEmoji} ${record.cropType.toUpperCase()}',
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _quantityLabel(record.weightKg),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context).inlineText('kg harvested'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            AppLocalizations.of(context).inlineText(
                '${record.crates} ${record.crates == 1 ? 'crate' : 'crates'} • '
                'Grade ${record.grade.isEmpty ? '—' : record.grade}'),
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: 'VALUE',
                  value: value > 0 ? _money(value) : 'Not set',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStat(
                  label: 'BUYER',
                  value: buyer?.name ?? (totalSold > 0 ? 'Recorded' : '—'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStat(
                  label: 'SOLD',
                  value: '${totalSold.toStringAsFixed(1)} kg',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statsGrid(Harvest record) {
    final stats = [
      (
        label: 'HARVEST WEIGHT',
        value: '${record.weightKg.toStringAsFixed(1)} kg'
      ),
      (label: 'CRATES USED', value: '${record.crates} units'),
      (
        label: 'AVG PER PLANT',
        value: record.avgPerPlantGrams > 0
            ? '${record.avgPerPlantGrams.toStringAsFixed(0)} g'
            : 'Not recorded',
      ),
      (
        label: 'QUALITY GRADE',
        value: record.grade.isEmpty ? record.quality : record.grade,
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.72,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: stats
          .map(
            (stat) => HarvestCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HarvestSmallCaps(stat.label),
                  const SizedBox(height: 8),
                  Text(
                    stat.value,
                    style: const TextStyle(
                      color: HarvestUi.greenDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _photosSection(BuildContext context, List<String> urls) => Column(
        children: [
          const HarvestSectionHeading(title: 'Photos'),
          if (urls.isEmpty)
            HarvestCard(
              child: Text(
                AppLocalizations.of(context)
                    .inlineText('No photos attached to this harvest.'),
                style: const TextStyle(color: HarvestUi.muted, fontSize: 12),
              ),
            )
          else
            SizedBox(
              height: 104,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: urls.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) => _photo(context, urls[index]),
              ),
            ),
        ],
      );

  Widget _photo(BuildContext context, String url) {
    final image = _photoImage(context, url, width: 120);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: GestureDetector(
        onTap: () => _showPhotoViewer(context, url),
        child: image,
      ),
    );
  }

  Widget _photoImage(BuildContext context, String url, {double? width}) {
    Widget image;
    if (url.startsWith('data:')) {
      try {
        image = Image.memory(
          base64Decode(url.substring(url.indexOf(',') + 1)),
          width: width,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _brokenPhoto(context, width: width),
        );
      } on FormatException {
        image = _brokenPhoto(context, width: width);
      }
    } else {
      final uri = Uri.tryParse(url);
      if (uri == null ||
          (uri.scheme != 'http' && uri.scheme != 'https') ||
          uri.host.isEmpty) {
        image = _brokenPhoto(context, width: width);
      } else {
        image = Image.network(
          url,
          width: width,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _brokenPhoto(context, width: width, loading: true);
          },
          errorBuilder: (_, __, ___) => _brokenPhoto(context, width: width),
        );
      }
    }
    return image;
  }

  Future<void> _showPhotoViewer(BuildContext context, String url) =>
      showDialog<void>(
        context: context,
        builder: (context) => Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: _photoImage(context, url),
                ),
              ),
              Positioned(
                top: 24,
                right: 12,
                child: IconButton(
                  color: Colors.white,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _brokenPhoto(
    BuildContext context, {
    double? width,
    bool loading = false,
  }) =>
      Container(
        width: width,
        color: HarvestUi.greenLight,
        alignment: Alignment.center,
        child: loading
            ? const CircularProgressIndicator(strokeWidth: 2)
            : Text(
                AppLocalizations.of(context).inlineText('📷'),
                style: const TextStyle(fontSize: 28),
              ),
      );

  Widget _notesSection(BuildContext context, Harvest record) => Column(
        children: [
          HarvestSectionHeading(
            title: AppLocalizations.of(context).inlineText('Notes'),
          ),
          HarvestCard(
            child: Text(
              record.notes.isEmpty ? 'No notes added.' : record.notes,
              style: const TextStyle(
                color: Color(0xFF526C54),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      );

  Widget _comparisonSection(
    BuildContext context,
    List<Harvest> related,
    Harvest record,
  ) {
    final cycles = [...related, record]
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final visible =
        cycles.length > 5 ? cycles.sublist(cycles.length - 5) : cycles;
    if (visible.isEmpty) return const SizedBox.shrink();
    final maxYield = visible.fold<double>(
      0,
      (max, item) => item.weightKg > max ? item.weightKg : max,
    );
    final avg = visible.fold<double>(0, (sum, item) => sum + item.weightKg) /
        visible.length;
    return Column(
      children: [
        const HarvestSectionHeading(title: 'Compare to recent harvests'),
        HarvestCard(
          child: Column(
            children: [
              SizedBox(
                height: 128,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var index = 0; index < visible.length; index++)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 25,
                              height: 94 *
                                  (visible[index].weightKg /
                                      (maxYield == 0 ? 1 : maxYield)),
                              decoration: BoxDecoration(
                                color: visible[index].id == record.id
                                    ? HarvestUi.green
                                    : HarvestUi.greenMedium,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              DateFormat.MMMd().format(visible[index].dateTime),
                              style: const TextStyle(
                                color: HarvestUi.muted,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: Color(0xFFEAF1E7)),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context)
                      .inlineText('Average ${avg.toStringAsFixed(1)} kg • '
                          'Current ${record.weightKg.toStringAsFixed(1)} kg'),
                  style: const TextStyle(
                    color: HarvestUi.muted,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _saleSection(
    BuildContext context,
    Harvest record,
    List<HarvestSale> sales,
    List<HarvestBuyer> buyers,
  ) =>
      Column(
        children: [
          HarvestSectionHeading(
            title: 'Sales & payments',
            action: 'Record sale',
            onAction: () => _recordSale(context, record, buyers),
          ),
          HarvestCard(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: sales.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      AppLocalizations.of(context)
                          .inlineText('No sales recorded for this harvest.'),
                      style:
                          const TextStyle(color: HarvestUi.muted, fontSize: 12),
                    ),
                  )
                : Column(
                    children: [
                      for (var index = 0; index < sales.length; index++) ...[
                        _saleTile(context, sales[index], buyers),
                        if (index != sales.length - 1)
                          const Divider(
                            height: 1,
                            color: Color(0xFFEAF1E7),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      );

  Widget _saleTile(
    BuildContext context,
    HarvestSale sale,
    List<HarvestBuyer> buyers,
  ) {
    final buyer = buyers.where((item) => item.id == sale.buyerId).firstOrNull;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const _SaleIcon(icon: Icons.storefront_rounded),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  buyer?.name ?? sale.marketName,
                  style: const TextStyle(
                    color: HarvestUi.greenDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).inlineText(
                      '${DateFormat.MMMd().format(sale.date)} • '
                      '${sale.weightKg.toStringAsFixed(1)} kg @ '
                      '${_money(sale.pricePerKg)}/kg • ${sale.paymentMethod}'),
                  style: const TextStyle(color: HarvestUi.muted, fontSize: 9),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _money(sale.total),
                style: const TextStyle(
                  color: HarvestUi.greenDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
              HarvestBadge(
                label: sale.paymentStatus,
                color: sale.paymentStatus == 'Paid now'
                    ? HarvestUi.green
                    : const Color(0xFF8A6A00),
                backgroundColor: sale.paymentStatus == 'Paid now'
                    ? HarvestUi.greenLight
                    : const Color(0xFFFFF2B2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context, Harvest record) => Row(
        children: [
          Expanded(
            child: HarvestOutlineButton(
              label: AppLocalizations.of(context).inlineText('Add buyer'),
              onPressed: () => _addBuyer(context),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: HarvestPrimaryButton(
              label: 'Edit harvest',
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => LogHarvestPage(harvest: record),
                ),
              ),
            ),
          ),
        ],
      );

  Future<void> _addBuyer(BuildContext context) async {
    final result = await showDialog<HarvestBuyer>(
      context: context,
      builder: (_) => const _BuyerDialog(),
    );
    if (result == null) return;
    try {
      await HarvestRepository.instance.saveBuyer(result);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).inlineText('Buyer saved.'),
            ),
          ),
        );
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .inlineText('Could not save buyer: $error'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _shareReport(BuildContext context, Harvest record) async {
    try {
      await HarvestReportService.shareHarvests(
        [record],
        title: '${record.cropType} harvest report',
      );
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .inlineText('Could not export report: $error'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _deleteHarvest(BuildContext context, Harvest record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).inlineText('Delete harvest?')),
        content: Text(
          AppLocalizations.of(context).inlineText(
            'This also removes its linked sales from harvest analytics.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).inlineText('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GreenPlanPopupTheme.destructiveSurface,
              foregroundColor: GreenPlanPopupTheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).inlineText('Delete')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await HarvestRepository.instance.deleteHarvest(record);
      if (context.mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .inlineText('Could not delete harvest: $error'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _recordSale(
    BuildContext context,
    Harvest record,
    List<HarvestBuyer> buyers,
  ) async {
    if (buyers.isEmpty) {
      await _addBuyer(context);
      final savedBuyers = await HarvestRepository.instance.loadBuyers();
      if (!context.mounted || savedBuyers.isEmpty) return;
      return _recordSale(context, record, savedBuyers);
    }
    final result = await showDialog<HarvestSale>(
      context: context,
      builder: (_) => _SaleDialog(harvest: record, buyers: buyers),
    );
    if (result == null) return;
    try {
      await HarvestRepository.instance.saveSale(result);
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .inlineText('Could not record sale: $error'),
            ),
          ),
        );
      }
    }
  }

  String _money(double value) =>
      'Rs. ${NumberFormat('#,##0.00').format(value)}';
  String _quantityLabel(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}

class _BuyerDialog extends StatefulWidget {
  const _BuyerDialog();

  @override
  State<_BuyerDialog> createState() => _BuyerDialogState();
}

class _BuyerDialogState extends State<_BuyerDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(AppLocalizations.of(context).inlineText('Add buyer')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _name,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).inlineText('Buyer name'),
                ),
              ),
              TextField(
                controller: _phone,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).inlineText('Phone'),
                ),
              ),
              TextField(
                controller: _location,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).inlineText('Location'),
                ),
              ),
              TextField(
                controller: _notes,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).inlineText('Notes'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).inlineText('Cancel')),
          ),
          FilledButton(
            onPressed: _name.text.trim().isEmpty
                ? null
                : () => Navigator.pop(
                      context,
                      HarvestBuyer(
                        id: '',
                        userId: HarvestRepository.instance.userId,
                        name: _name.text.trim(),
                        phone: _phone.text.trim(),
                        location: _location.text.trim(),
                        notes: _notes.text.trim(),
                      ),
                    ),
            child: Text(AppLocalizations.of(context).inlineText('Save buyer')),
          ),
        ],
      );
}

class _SaleDialog extends StatefulWidget {
  const _SaleDialog({required this.harvest, required this.buyers});

  final Harvest harvest;
  final List<HarvestBuyer> buyers;

  @override
  State<_SaleDialog> createState() => _SaleDialogState();
}

class _SaleDialogState extends State<_SaleDialog> {
  final _weight = TextEditingController();
  final _rate = TextEditingController();
  String? _buyerId;
  String _status = 'Pending';
  String _method = 'Cash';

  @override
  void initState() {
    super.initState();
    _weight.text = widget.harvest.weightKg.toString();
  }

  @override
  void dispose() {
    _weight.dispose();
    _rate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(AppLocalizations.of(context).inlineText('Record sale')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _buyerId,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).inlineText('Buyer'),
                ),
                items: widget.buyers
                    .map(
                      (buyer) => DropdownMenuItem(
                        value: buyer.id,
                        child: Text(buyer.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _buyerId = value),
              ),
              TextField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).inlineText('Weight (kg)'),
                ),
              ),
              TextField(
                controller: _rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).inlineText('Price per kg'),
                ),
              ),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).inlineText('Payment status'),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'Pending',
                    child: Text(
                      AppLocalizations.of(context).inlineText('Pending'),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Paid now',
                    child: Text(
                      AppLocalizations.of(context).inlineText('Paid'),
                    ),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _status = value ?? 'Pending'),
              ),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).inlineText('Payment method'),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'Cash',
                    child: Text(
                      AppLocalizations.of(context).inlineText('Cash'),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Bank transfer',
                    child: Text(
                      AppLocalizations.of(context).inlineText('Bank transfer'),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Other',
                    child: Text(
                      AppLocalizations.of(context).inlineText('Other'),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _method = value ?? 'Cash'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).inlineText('Cancel')),
          ),
          FilledButton(
            onPressed: _buyerId == null
                ? null
                : () {
                    Navigator.pop(
                      context,
                      HarvestSale(
                        id: '',
                        userId: HarvestRepository.instance.userId,
                        harvestId: widget.harvest.id,
                        buyerId: _buyerId,
                        marketName: '',
                        date: DateTime.now(),
                        weightKg: double.tryParse(_weight.text) ?? 0,
                        pricePerKg: double.tryParse(_rate.text) ?? 0,
                        total: 0,
                        paymentStatus: _status,
                        paymentMethod: _method,
                      ),
                    );
                  },
            child: Text(AppLocalizations.of(context).inlineText('Save sale')),
          ),
        ],
      );
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xD9FFFFFF),
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
}

class _SaleIcon extends StatelessWidget {
  const _SaleIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: HarvestUi.greenLight,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 18, color: HarvestUi.green),
      );
}

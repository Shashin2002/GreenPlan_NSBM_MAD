import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../harvest/data/harvest_models.dart';
import '../harvest/data/harvest_repository.dart';
import 'finance_store.dart';
import 'finance_widgets.dart';

class BuyerForm extends StatefulWidget {
  const BuyerForm({required this.store, super.key, this.buyer});
  final FinanceStore store;
  final FinanceRow? buyer;
  @override
  State<BuyerForm> createState() => _BuyerFormState();
}

class _BuyerFormState extends State<BuyerForm> {
  final form = GlobalKey<FormState>();
  final fields = List.generate(5, (_) => TextEditingController());
  final List<String> crops = [];
  final List<CropLibraryCrop> _libraryCrops = [];
  final selected = <String>{};
  late final StreamSubscription<List<CropLibraryCrop>> _cropSubscription;
  String terms = 'Cash on delivery';
  bool saving = false;
  @override
  void initState() {
    super.initState();
    final b = widget.buyer;
    if (b != null) {
      for (var i = 0; i < 5; i++) {
        fields[i].text =
            (b[['name', 'contact', 'phone', 'location', 'notes'][i]] ?? '')
                .toString();
      }
      selected.addAll((b['crops'] as List).cast<String>());
      terms = b['terms'] as String;
    }
    _cropSubscription = HarvestRepository.instance.watchCropLibrary().listen(
      (library) {
        if (!mounted) return;
        setState(() {
          _libraryCrops
            ..clear()
            ..addAll(library);
          crops
            ..clear()
            ..addAll({
              ...library.map((crop) => crop.name),
              ...selected,
            });
        });
      },
      onError: (Object error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)
                    .message('uiCouldNotLoadCrops', {'value0': error}),
              ),
            ),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _cropSubscription.cancel();
    for (final c in fields) {
      c.dispose();
    }
    super.dispose();
  }

  String _cropEmoji(String crop) =>
      _libraryCrops
          .where((item) => item.name.toLowerCase() == crop.toLowerCase())
          .firstOrNull
          ?.emoji ??
      '🌱';

  Future<void> _addPreferredCrop() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiAddCustomCrop')),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 30,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).message('uiCropName'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(AppLocalizations.of(context).message('save')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;
    try {
      final crop = await HarvestRepository.instance.saveCustomCrop(
        name: name,
        emoji: '🌱',
      );
      if (!mounted) return;
      setState(() {
        crops.add(crop.name);
        _libraryCrops.add(crop);
        selected.add(crop.name);
      });
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiCouldNotAddCrop', {'value0': error}),
            ),
          ),
        );
      }
    }
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      final buyer = {
        'id': widget.buyer?['id'] ?? widget.store.id(),
        'name': fields[0].text.trim(),
        'contact': fields[1].text.trim(),
        'phone': fields[2].text.trim(),
        'location': fields[3].text.trim(),
        'notes': fields[4].text.trim(),
        'crops': selected.toList(),
        'terms': terms,
      };
      await HarvestRepository.instance.saveBuyer(
        HarvestBuyer(
          id: buyer['id']! as String,
          userId: HarvestRepository.instance.userId,
          name: buyer['name']! as String,
          phone: buyer['phone']! as String,
          location: buyer['location']! as String,
          notes: buyer['notes']! as String,
          contact: buyer['contact']! as String,
          crops: (buyer['crops']! as List).cast<String>(),
          terms: buyer['terms']! as String,
        ),
      );
      // Keep the injected finance ledger up to date as well as the harvest
      // repository, since it may be scoped to a different local session.
      await widget.store.saveBuyer(buyer);
      await widget.store.load();
      if (mounted) Navigator.pop(context, buyer['id']);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiCouldNotSaveBuyerPleaseRetry'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> importContact() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['vcf'],
        withData: true,
      );
      if (result == null) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) throw StateError('No contact data');
      final text = utf8.decode(bytes).replaceAll(RegExp(r'\r?\n[ \t]'), '');
      final contacts = <Map<String, String>>[];
      for (final block in text.split('BEGIN:VCARD').skip(1)) {
        final name = RegExp(r'^FN[^:]*:(.*)$', multiLine: true)
            .firstMatch(block)
            ?.group(1)
            ?.trim();
        final phone = RegExp(r'^TEL[^:]*:(.*)$', multiLine: true)
            .firstMatch(block)
            ?.group(1)
            ?.trim();
        if (name != null) contacts.add({'name': name, 'phone': phone ?? ''});
      }
      if (contacts.isEmpty) throw const FormatException('No contacts');
      if (!mounted) return;
      final choice = await showDialog<Map<String, String>>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(AppLocalizations.of(context).message('uiChooseAContact')),
          children: contacts
              .map(
                (c) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, c),
                  child: Text(
                    '${c['name']}  ${c['phone']}',
                  ),
                ),
              )
              .toList(),
        ),
      );
      if (choice != null && mounted) {
        fields[0].text = choice['name'] ?? '';
        fields[2].text = choice['phone'] ?? '';
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiChooseAValidExportedVcfContactsFile'),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => FinanceFormShell(
        title: widget.buyer == null
            ? AppLocalizations.of(context).message('uiAddABuyer')
            : AppLocalizations.of(context).message('uiEditBuyer'),
        maxWidth: MediaQuery.sizeOf(context).width >= 1200
            ? 900
            : MediaQuery.sizeOf(context).width >= 700
                ? 720
                : double.infinity,
        subtitle: AppLocalizations.of(context)
            .message('uiSaveBuyerDetailsToSpeedUpFutureSales'),
        trailing: 'Step 1 of 2',
        children: [
          Form(
            key: form,
            child: FinanceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    financeLabel(
                      context,
                      [
                        AppLocalizations.of(context).message('uiBuyerName'),
                        AppLocalizations.of(context).message('uiContactPerson'),
                        AppLocalizations.of(context).message('phone'),
                        AppLocalizations.of(context).message('location'),
                      ][i],
                    ),
                    TextFormField(
                      controller: fields[i],
                      keyboardType:
                          i == 2 ? TextInputType.phone : TextInputType.text,
                      decoration: financeInput(
                        context,
                        [
                          AppLocalizations.of(context)
                              .message('uiEGKandyMarket'),
                          AppLocalizations.of(context).message('uiEGMrSilva'),
                          '+94  77 987 6543',
                          AppLocalizations.of(context)
                              .message('uiKandyCentralMarket'),
                        ][i],
                      ),
                      validator: (v) {
                        if (i == 0 && (v ?? '').trim().isEmpty) {
                          return AppLocalizations.of(context)
                              .message('uiEnterABuyerName');
                        }
                        if (i == 2 &&
                            (v ?? '').isNotEmpty &&
                            !RegExp(r'^\+?[\d\s()-]{7,20}$').hasMatch(v!)) {
                          return AppLocalizations.of(context)
                              .message('validPhoneRequired');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
          financeTitle(
            context,
            AppLocalizations.of(context).message('uiPreferredCrops'),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...crops.map(
                (c) => FilterChip(
                  label: Text(
                    '${_cropEmoji(c)} $c',
                  ),
                  selected: selected.contains(c),
                  selectedColor: financeGreen,
                  labelStyle: TextStyle(
                    color: selected.contains(c) ? Colors.white : financeInk,
                    fontWeight: FontWeight.bold,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide.none,
                  showCheckmark: false,
                  onSelected: (v) => setState(
                    () => v ? selected.add(c) : selected.remove(c),
                  ),
                ),
              ),
              ActionChip(
                label: Text(AppLocalizations.of(context).message('uiAdd')),
                onPressed: _addPreferredCrop,
              ),
            ],
          ),
          financeTitle(
            context,
            AppLocalizations.of(context).message('uiPaymentTerms'),
          ),
          FinanceCard(
            child: Column(
              children: [
                for (final t in [
                  'Cash on delivery',
                  'Weekly settlement',
                  '30-day credit',
                ])
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: financeGreen,
                    inactiveTrackColor: const Color(0xFFDCFCE7),
                    inactiveThumbColor: Colors.white,
                    trackOutlineColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                    title: Text(
                      AppLocalizations.of(context).catalogText(t),
                      style: const TextStyle(
                        color: financeInk,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    value: terms == t,
                    onChanged: (_) => setState(() => terms = t),
                  ),
              ],
            ),
          ),
          FinanceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                financeLabel(
                  context,
                  AppLocalizations.of(context).message('notes'),
                ),
                TextField(
                  controller: fields[4],
                  maxLines: 3,
                  decoration: financeInput(
                    context,
                    AppLocalizations.of(context)
                        .message('uiPrefersGradeATomatoesPickupOnWednesdays'),
                  ),
                ),
              ],
            ),
          ),
          financeButton(
            context,
            saving
                ? AppLocalizations.of(context).message('uiSaving')
                : AppLocalizations.of(context).message('uiSaveBuyer'),
            saving ? null : save,
          ),
          const SizedBox(height: 10),
          financeButton(
            context,
            AppLocalizations.of(context).message('uiImportFromContacts'),
            saving ? null : importContact,
            outlined: true,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              AppLocalizations.of(context)
                  .message('uiImportAnExportedVcfContactsFile'),
              style: const TextStyle(color: financeMuted, fontSize: 11),
            ),
          ),
        ],
      );
}

class SaleForm extends StatefulWidget {
  const SaleForm({required this.store, super.key, this.sale});
  final FinanceStore store;
  final FinanceRow? sale;
  @override
  State<SaleForm> createState() => _SaleFormState();
}

class _SaleFormState extends State<SaleForm> {
  final form = GlobalKey<FormState>();
  final weight = TextEditingController(),
      rate = TextEditingController(),
      notes = TextEditingController();
  String? harvestId, buyerId;
  String status = 'Paid now', method = 'Cash';
  DateTime date = DateTime.now();
  bool saving = false;
  double get total =>
      (double.tryParse(weight.text) ?? 0) * (double.tryParse(rate.text) ?? 0);
  @override
  void initState() {
    super.initState();
    final s = widget.sale;
    harvestId = s?['harvestId'] as String?;
    buyerId = s?['buyerId'] as String?;
    if (s != null) {
      weight.text = '${s['weight']}';
      rate.text = '${s['rate']}';
      notes.text = s['notes'] as String;
      status = s['status'] as String;
      method = s['method'] as String;
      date = DateTime.parse(s['date'] as String);
    }
    weight.addListener(update);
    rate.addListener(update);
  }

  void update() {
    setState(() {});
  }

  @override
  void dispose() {
    weight.dispose();
    rate.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> save({required bool draft}) async {
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      final h = widget.store.harvests.firstWhere((h) => h['id'] == harvestId);
      if (widget.store.demo) {
        await widget.store.saveSale({
          'id': widget.sale?['id'] ?? widget.store.id(),
          'harvestId': harvestId,
          'buyerId': buyerId,
          'crop': h['crop'],
          'weight': double.parse(weight.text),
          'rate': double.parse(rate.text),
          'date': date.toIso8601String(),
          'status': status,
          'method': method,
          'notes': notes.text.trim(),
          'draft': draft,
        });
      } else {
        await HarvestRepository.instance.saveSale(
          HarvestSale(
            id: widget.sale?['id'] as String? ?? '',
            userId: HarvestRepository.instance.userId,
            harvestId: harvestId!,
            buyerId: buyerId,
            marketName: '',
            date: date,
            weightKg: double.parse(weight.text),
            pricePerKg: double.parse(rate.text),
            total: total,
            paymentStatus: status,
            paymentMethod: method,
          ),
        );
        await widget.store.load();
      }
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is StateError
                  ? e.message
                  : AppLocalizations.of(context)
                      .message('uiCouldNotSaveSalePleaseRetry'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> addBuyer() async {
    final id = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => BuyerForm(store: widget.store)),
    );
    if (mounted) setState(() => buyerId = id ?? buyerId);
  }

  Future<void> addHarvest() async {
    final existingIds = widget.store.harvests.map((h) => h['id']).toSet();
    final saved = await financeEditor(context, widget.store, 'Harvest');
    if (!mounted || !saved) return;
    final added = widget.store.harvests
        .where((h) => !existingIds.contains(h['id']))
        .firstOrNull;
    setState(() {
      harvestId = added?['id'] as String? ?? harvestId;
    });
  }

  @override
  Widget build(BuildContext context) => FinanceFormShell(
        title: widget.sale == null
            ? AppLocalizations.of(context).message('uiLogASale')
            : AppLocalizations.of(context).message('uiEditSale'),
        subtitle: AppLocalizations.of(context)
            .message('uiRecordCropSalesToTrackYourFarmIncome'),
        trailing: widget.sale == null ? 'New Sale' : 'Edit Sale',
        closeButton: true,
        topPadding: 52,
        maxWidth: MediaQuery.sizeOf(context).width >= 1200
            ? 900
            : MediaQuery.sizeOf(context).width >= 700
                ? 720
                : double.infinity,
        titleFontSize: 28,
        children: [
          FinanceCard(
            color: financeGreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).message('uiTOTALAMOUNT'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 10),
                Text.rich(
                  key: const Key('sale-total'),
                  TextSpan(
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context).message('uiRs'),
                        style: const TextStyle(fontSize: 16),
                      ),
                      TextSpan(
                        text: total.isFinite
                            ? NumberFormat('#,##0.##').format(total)
                            : AppLocalizations.of(context)
                                .message('uiEnterAValidAmount'),
                      ),
                    ],
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 40,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppLocalizations.of(context)
                      .message('uiAutoCalculatedFromWeightRate'),
                  style: const TextStyle(
                    color: Color(0xFFCEEDD1),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Form(
            key: form,
            child: FinanceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  financeLabel(
                    context,
                    AppLocalizations.of(context).message('uiHarvestEntry'),
                  ),
                  DropdownButtonFormField<String>(
                    key: ValueKey(
                      'harvest-$harvestId-${widget.store.harvests.length}',
                    ),
                    initialValue: harvestId,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.expand_more,
                      size: 18,
                      color: financeGreen,
                    ),
                    decoration: financeInput(
                      context,
                      AppLocalizations.of(context).message('uiChooseAHarvest'),
                    ),
                    items: widget.store.harvests
                        .map(
                          (h) => DropdownMenuItem<String>(
                            value: h['id'] as String,
                            child: Text(
                              AppLocalizations.of(context)
                                  .message('uiKgAvailable', {
                                'value0': cropEmoji(
                                  (h['cropEmoji'] as String?)?.isNotEmpty ??
                                          false
                                      ? h['cropEmoji'] as String
                                      : h['crop'] as String,
                                ),
                                'value1': h['crop'],
                                'value2': NumberFormat('0.##').format(
                                  widget.store.available(
                                    h,
                                    excluding: widget.sale?['id'] as String?,
                                  ),
                                ),
                                'value3': DateFormat(
                                  'MMM d',
                                  Localizations.localeOf(context).languageCode,
                                ).format(DateTime.parse(h['date'] as String)),
                              }),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: financeInk,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    validator: (v) => v == null
                        ? AppLocalizations.of(context)
                            .message('uiSelectAHarvest')
                        : null,
                    onChanged: (v) => setState(() => harvestId = v),
                  ),
                  if (widget.store.harvests.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        AppLocalizations.of(context)
                            .message('uiAddAHarvestEntryToRecordYourFirstSale'),
                      ),
                    ),
                  if (widget.store.harvests.isEmpty)
                    TextButton.icon(
                      onPressed: saving ? null : addHarvest,
                      icon: const Icon(Icons.add, color: financeGreen),
                      label: Text(
                        AppLocalizations.of(context)
                            .message('uiAddHarvestEntry'),
                      ),
                    ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            financeLabel(
                              context,
                              AppLocalizations.of(context)
                                  .message('uiWeightSold'),
                            ),
                            TextFormField(
                              controller: weight,
                              style: const TextStyle(
                                color: financeInk,
                                fontWeight: FontWeight.w700,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration:
                                  financeInput(context, '18', suffix: 'kg'),
                              validator: (value) => AppLocalizations.of(context)
                                  .validationText(positive(value)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            financeLabel(
                              context,
                              AppLocalizations.of(context).message('uiRate'),
                            ),
                            TextFormField(
                              controller: rate,
                              style: const TextStyle(
                                color: financeInk,
                                fontWeight: FontWeight.w700,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration:
                                  financeInput(context, '670', suffix: 'Rs/kg'),
                              validator: (value) => AppLocalizations.of(context)
                                  .validationText(positive(value)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  financeLabel(
                    context,
                    AppLocalizations.of(context).message('uiBuyer'),
                  ),
                  DropdownButtonFormField<String>(
                    key: ValueKey(
                      'buyer-$buyerId-${widget.store.buyers.length}',
                    ),
                    initialValue: buyerId,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.expand_more,
                      size: 18,
                      color: financeGreen,
                    ),
                    decoration: financeInput(
                      context,
                      AppLocalizations.of(context).message('uiSelectABuyer'),
                    ),
                    items: widget.store.buyers
                        .map(
                          (b) => DropdownMenuItem<String>(
                            value: b['id'] as String,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: const Color(0xFF4CD788),
                                  child: Text(
                                    (b['name'] as String)
                                        .trim()
                                        .split(RegExp(r'\s+'))
                                        .where((part) => part.isNotEmpty)
                                        .take(2)
                                        .map((part) => part.substring(0, 1))
                                        .join()
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    b['name'] as String,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: financeInk,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    validator: (v) => v == null
                        ? AppLocalizations.of(context).message('uiSelectABuyer')
                        : null,
                    onChanged: (v) => setState(() => buyerId = v),
                  ),
                  if (widget.store.buyers.isEmpty)
                    TextButton.icon(
                      onPressed: saving ? null : addBuyer,
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(
                        AppLocalizations.of(context).message('uiAddBuyer'),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            financeLabel(
                              context,
                              AppLocalizations.of(context).message('date'),
                            ),
                            OutlinedButton(
                              onPressed: () async {
                                final d = await showDatePicker(
                                  context: context,
                                  initialDate: date,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime.now(),
                                );
                                if (d != null && mounted) {
                                  setState(
                                    () => date = DateTime(
                                      d.year,
                                      d.month,
                                      d.day,
                                      date.hour,
                                      date.minute,
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                DateFormat('yyyy-MM-dd').format(date),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            financeLabel(
                              context,
                              AppLocalizations.of(context).message('uiTime'),
                            ),
                            OutlinedButton(
                              onPressed: () async {
                                final t = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.fromDateTime(date),
                                );
                                if (t != null && mounted) {
                                  setState(
                                    () => date = DateTime(
                                      date.year,
                                      date.month,
                                      date.day,
                                      t.hour,
                                      t.minute,
                                    ),
                                  );
                                }
                              },
                              child: Text(DateFormat('HH:mm').format(date)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          financeTitle(
            context,
            AppLocalizations.of(context).message('uiPaymentStatus'),
          ),
          FinanceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (final s in ['Paid now', 'Pending', 'Credit'])
                      Expanded(
                        child: Padding(
                          padding:
                              EdgeInsets.only(right: s == 'Credit' ? 0 : 8),
                          child: SizedBox(
                            height: 48,
                            child: Semantics(
                              selected: status == s,
                              child: TextButton(
                                onPressed: saving
                                    ? null
                                    : () => setState(() => status = s),
                                style: TextButton.styleFrom(
                                  backgroundColor: status == s
                                      ? financeGreen
                                      : financeBackground,
                                  foregroundColor:
                                      status == s ? Colors.white : financeInk,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  AppLocalizations.of(context).inlineText(s),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                financeLabel(
                  context,
                  AppLocalizations.of(context).message('uiPaymentMethod'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.expand_more,
                    size: 18,
                    color: financeGreen,
                  ),
                  decoration: financeInput(
                    context,
                    AppLocalizations.of(context).message('uiPaymentMethod'),
                  ),
                  items: ['Cash', 'Bank transfer', 'Card', 'Mobile payment']
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            m == 'Cash'
                                ? AppLocalizations.of(context)
                                    .message('uiCash1b392d')
                                : AppLocalizations.of(context).inlineText(m),
                            style: const TextStyle(
                              color: financeInk,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => method = v!),
                ),
              ],
            ),
          ),
          FinanceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                financeLabel(
                  context,
                  AppLocalizations.of(context)
                      .message('fertilizerInventoryNotes'),
                ),
                TextField(
                  controller: notes,
                  maxLines: 3,
                  minLines: 3,
                  decoration: financeInput(
                    context,
                    AppLocalizations.of(context)
                        .message('uiBuyerAskedForGradeANextTime'),
                  ),
                ),
              ],
            ),
          ),
          FinanceCard(
            color: const Color(0xFFE6F5E8),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context).inlineText('📊'),
                  style: const TextStyle(fontSize: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)
                            .message('uiThisSaleWillAddToYour', {
                          'value0': money(total.isFinite ? total : 0),
                          'value1': DateFormat(
                            'MMMM',
                            Localizations.localeOf(context).languageCode,
                          ).format(date),
                        }) +
                        AppLocalizations.of(context).message(
                            'uiAndUpdateYourAnalyticsDashboardDraftsAreExcluded',
                            {
                              'value0':
                                  AppLocalizations.of(context).catalogText(
                                status == 'Paid now'
                                    ? 'paid income'
                                    : 'receivables',
                              ),
                            }),
                    style: const TextStyle(
                      color: financeInk,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 62,
            child: Row(
              children: [
                Expanded(
                  child: financeButton(
                    context,
                    AppLocalizations.of(context).message('uiSaveAsDraft'),
                    saving ? null : () => save(draft: true),
                    outlined: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: financeButton(
                    context,
                    saving
                        ? AppLocalizations.of(context).message('uiSaving')
                        : AppLocalizations.of(context).message('uiSaveSale'),
                    saving ? null : () => save(draft: false),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

String? positive(String? value) {
  final n = double.tryParse(value ?? '');
  return n == null || !n.isFinite || n <= 0 ? 'Enter a positive number' : null;
}

/// Shared editor for harvests, expenses and plan assumptions.
Future<bool> financeEditor(
  BuildContext context,
  FinanceStore store,
  String kind,
) async {
  final isPlan = kind == 'Plan';
  final harvest = kind == 'Harvest';
  final names = isPlan
      ? [
          'Structure',
          'Irrigation',
          'Crop inputs',
          'revenue',
          'plants',
          'loss',
          'health',
        ]
      : harvest
          ? ['Crop name', 'Weight (kg)']
          : ['Description', 'Category', 'Amount (LKR)'];
  final controllers = [
    for (final n in names)
      TextEditingController(
        text: isPlan && store.plan[n] != null ? '${store.plan[n]}' : '',
      ),
  ];
  final form = GlobalKey<FormState>();
  var date = DateTime.now();
  var busy = false;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialog) => AlertDialog(
        title: Text(
          isPlan
              ? AppLocalizations.of(context).message('uiEditPlanAssumptions')
              : AppLocalizations.of(context).message('uiAdd660727', {
                  'value0': AppLocalizations.of(context)
                      .catalogText(kind.toLowerCase()),
                }),
        ),
        content: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < names.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextFormField(
                        controller: controllers[i],
                        decoration: InputDecoration(
                          labelText: names[i] == 'revenue'
                              ? AppLocalizations.of(context)
                                  .message('uiProjectedRevenueLKR')
                              : names[i] == 'health'
                                  ? AppLocalizations.of(context)
                                      .message('uiObservedHealthScoreOptional')
                                  : AppLocalizations.of(context)
                                      .catalogText(names[i]),
                        ),
                        keyboardType: isPlan || i == names.length - 1
                            ? const TextInputType.numberWithOptions(
                                decimal: true,
                              )
                            : TextInputType.text,
                        validator: (v) {
                          if (names[i] == 'health' &&
                              (v ?? '').trim().isEmpty) {
                            return null;
                          }
                          if ((v ?? '').trim().isEmpty) {
                            return AppLocalizations.of(context)
                                .message('uiRequired');
                          }
                          if (isPlan || i == names.length - 1) {
                            final n = double.tryParse(v!);
                            if (n == null ||
                                !n.isFinite ||
                                n < 0 ||
                                (!isPlan && n == 0)) {
                              return AppLocalizations.of(context)
                                  .message('uiEnterAValidAmount');
                            }
                            if (names[i] == 'plants' &&
                                n != n.roundToDouble()) {
                              return AppLocalizations.of(context)
                                  .message('uiEnterAWholeNumber');
                            }
                            if (names[i] == 'health' && n > 10) {
                              return AppLocalizations.of(context)
                                  .message('uiUseAScoreFromTo');
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                  if (!isPlan)
                    TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (d != null) setDialog(() => date = d);
                      },
                      child: Text(
                        DateFormat.yMMMd(
                          Localizations.localeOf(context).languageCode,
                        ).format(date),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: busy
                ? null
                : () async {
                    if (!form.currentState!.validate()) return;
                    setDialog(() => busy = true);
                    try {
                      if (isPlan) {
                        await store.commit(
                          newPlan: {
                            for (var i = 0; i < names.length; i++)
                              names[i]: double.tryParse(controllers[i].text),
                          },
                        );
                      } else if (harvest) {
                        await store.commit(
                          newHarvests: [
                            ...store.harvests,
                            {
                              'id': store.id(),
                              'crop': controllers[0].text.trim(),
                              'weight': double.parse(controllers[1].text),
                              'date': date.toIso8601String(),
                            }
                          ],
                        );
                      } else {
                        await store.commit(
                          newExpenses: [
                            ...store.expenses,
                            {
                              'id': store.id(),
                              'description': controllers[0].text.trim(),
                              'category': controllers[1].text.trim(),
                              'amount': double.parse(controllers[2].text),
                              'date': date.toIso8601String(),
                            }
                          ],
                        );
                      }
                      if (ctx.mounted) Navigator.pop(ctx, true);
                    } on Object {
                      if (ctx.mounted) {
                        setDialog(() => busy = false);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.of(context)
                                  .message('uiCouldNotSavePleaseRetry'),
                            ),
                          ),
                        );
                      }
                    }
                  },
            child: Text(
              busy
                  ? AppLocalizations.of(context).message('uiSaving')
                  : AppLocalizations.of(context).message('save'),
            ),
          ),
        ],
      ),
    ),
  );
  // Dialog route may still be animating; controllers are reclaimed with the dialog.
  return result ?? false;
}

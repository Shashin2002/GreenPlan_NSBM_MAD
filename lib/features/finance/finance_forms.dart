import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../harvest/data/harvest_models.dart';
import '../harvest/data/harvest_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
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
                    .inlineText('Could not load crops: $error'),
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
        title: Text(AppLocalizations.of(context).inlineText('Add custom crop')),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 30,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).inlineText('Crop name'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).inlineText('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(AppLocalizations.of(context).inlineText('Save')),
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
                  .inlineText('Could not add crop: $error'),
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
                  .inlineText('Could not save buyer. Please retry.'),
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
          title:
              Text(AppLocalizations.of(context).inlineText('Choose a contact')),
          children: contacts
              .map(
                (c) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, c),
                  child: Text(
                    AppLocalizations.of(context)
                        .inlineText('${c['name']}  ${c['phone']}'),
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
                  .inlineText('Choose a valid exported .vcf contacts file.'),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => FinanceFormShell(
        title: widget.buyer == null ? 'Add a buyer' : 'Edit buyer',
        maxWidth: MediaQuery.sizeOf(context).width >= 1200
            ? 900
            : MediaQuery.sizeOf(context).width >= 700
                ? 720
                : double.infinity,
        subtitle: 'Save buyer details to speed up future sales.',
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
                      [
                        'Buyer name',
                        'Contact person',
                        'Phone',
                        'Location',
                      ][i],
                    ),
                    TextFormField(
                      controller: fields[i],
                      keyboardType:
                          i == 2 ? TextInputType.phone : TextInputType.text,
                      decoration: financeInput(
                        [
                          '🏪  e.g. Kandy Market',
                          '👤  e.g. Mr. Silva',
                          '+94  77 987 6543',
                          '📍  Kandy Central Market',
                        ][i],
                      ),
                      validator: (v) {
                        if (i == 0 && (v ?? '').trim().isEmpty) {
                          return 'Enter a buyer name';
                        }
                        if (i == 2 &&
                            (v ?? '').isNotEmpty &&
                            !RegExp(r'^\+?[\d\s()-]{7,20}$').hasMatch(v!)) {
                          return 'Enter a valid phone number';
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
          financeTitle('Preferred crops'),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...crops.map(
                (c) => FilterChip(
                  label: Text(
                    AppLocalizations.of(context)
                        .inlineText('${_cropEmoji(c)} $c'),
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
                label: Text(AppLocalizations.of(context).inlineText('+ Add')),
                onPressed: _addPreferredCrop,
              ),
            ],
          ),
          financeTitle('Payment terms'),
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
                      t,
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
                financeLabel('Notes'),
                TextField(
                  controller: fields[4],
                  maxLines: 3,
                  decoration: financeInput(
                    'Prefers Grade A tomatoes, pickup on Wednesdays...',
                  ),
                ),
              ],
            ),
          ),
          financeButton(
            saving ? 'Saving...' : 'Save buyer',
            saving ? null : save,
          ),
          const SizedBox(height: 10),
          financeButton(
            'Import from contacts',
            saving ? null : importContact,
            outlined: true,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              AppLocalizations.of(context)
                  .inlineText('Import an exported .vcf contacts file.'),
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
                  : 'Could not save sale. Please retry.',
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
        title: widget.sale == null ? 'Log a sale \u{1F4B0}' : 'Edit sale',
        subtitle: 'Record crop sales to track your farm income.',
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
                  AppLocalizations.of(context).inlineText('TOTAL AMOUNT'),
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
                      const TextSpan(
                        text: 'Rs. ',
                        style: TextStyle(fontSize: 16),
                      ),
                      TextSpan(
                        text: total.isFinite
                            ? NumberFormat('#,##0.##').format(total)
                            : 'Enter a valid amount',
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
                      .inlineText('Auto-calculated from weight × rate'),
                  style: const TextStyle(
                    color: const Color(0xFFCEEDD1),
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
                  financeLabel('Harvest entry'),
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
                    decoration: financeInput('Choose a harvest'),
                    items: widget.store.harvests
                        .map(
                          (h) => DropdownMenuItem<String>(
                            value: h['id'] as String,
                            child: Text(
                              AppLocalizations.of(context).inlineText(
                                '${cropEmoji((h['cropEmoji'] as String?)?.isNotEmpty ?? false ? h['cropEmoji'] as String : h['crop'] as String)} ${h['crop']} • ${NumberFormat('0.##').format(widget.store.available(h, excluding: widget.sale?['id'] as String?))} kg available • ${DateFormat('MMM d').format(DateTime.parse(h['date'] as String))}',
                              ),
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
                    validator: (v) => v == null ? 'Select a harvest' : null,
                    onChanged: (v) => setState(() => harvestId = v),
                  ),
                  if (widget.store.harvests.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        AppLocalizations.of(context).inlineText(
                          'Add a harvest entry to record your first sale.',
                        ),
                      ),
                    ),
                  if (widget.store.harvests.isEmpty)
                    TextButton.icon(
                      onPressed: saving ? null : addHarvest,
                      icon: const Icon(Icons.add, color: financeGreen),
                      label: Text(
                        AppLocalizations.of(context)
                            .inlineText('Add harvest entry'),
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
                            financeLabel('Weight sold'),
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
                              decoration: financeInput('18', suffix: 'kg'),
                              validator: positive,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            financeLabel('Rate'),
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
                              decoration: financeInput('670', suffix: 'Rs/kg'),
                              validator: positive,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  financeLabel('Buyer'),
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
                    decoration: financeInput('Select a buyer'),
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
                    validator: (v) => v == null ? 'Select a buyer' : null,
                    onChanged: (v) => setState(() => buyerId = v),
                  ),
                  if (widget.store.buyers.isEmpty)
                    TextButton.icon(
                      onPressed: saving ? null : addBuyer,
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(
                        AppLocalizations.of(context).inlineText('Add buyer'),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            financeLabel('Date'),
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
                            financeLabel('Time'),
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
          financeTitle('Payment status'),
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
                                  s,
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
                financeLabel('Payment method'),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.expand_more,
                    size: 18,
                    color: financeGreen,
                  ),
                  decoration: financeInput('Payment method'),
                  items: ['Cash', 'Bank transfer', 'Card', 'Mobile payment']
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            m == 'Cash' ? '💵 Cash' : m,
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
                financeLabel('Notes (optional)'),
                TextField(
                  controller: notes,
                  maxLines: 3,
                  minLines: 3,
                  decoration:
                      financeInput('Buyer asked for Grade A next time...'),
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
                    '${AppLocalizations.of(context).inlineText(
                      'This sale will add ${money(total.isFinite ? total : 0)} to your ${DateFormat('MMMM').format(date)} ',
                    )}${status == 'Paid now' ? 'paid income' : 'receivables'} and update your analytics dashboard. Drafts are excluded.',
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
                    'Save as draft',
                    saving ? null : () => save(draft: true),
                    outlined: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: financeButton(
                    saving ? 'Saving...' : 'Save sale',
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
          isPlan ? 'Edit plan assumptions' : 'Add ${kind.toLowerCase()}',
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
                              ? 'Projected revenue (LKR)'
                              : names[i] == 'health'
                                  ? 'Observed health score (0–10, optional)'
                                  : names[i],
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
                          if ((v ?? '').trim().isEmpty) return 'Required';
                          if (isPlan || i == names.length - 1) {
                            final n = double.tryParse(v!);
                            if (n == null ||
                                !n.isFinite ||
                                n < 0 ||
                                (!isPlan && n == 0)) {
                              return 'Enter a valid amount';
                            }
                            if (names[i] == 'plants' &&
                                n != n.roundToDouble()) {
                              return 'Enter a whole number';
                            }
                            if (names[i] == 'health' && n > 10) {
                              return 'Use a score from 0 to 10';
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
                        DateFormat.yMMMd().format(date),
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
            child: Text(AppLocalizations.of(context).inlineText('Cancel')),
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
                                  .inlineText('Could not save. Please retry.'),
                            ),
                          ),
                        );
                      }
                    }
                  },
            child: Text(busy ? 'Saving...' : 'Save'),
          ),
        ],
      ),
    ),
  );
  // Dialog route may still be animating; controllers are reclaimed with the dialog.
  return result ?? false;
}

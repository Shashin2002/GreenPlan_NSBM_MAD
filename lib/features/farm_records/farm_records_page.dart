// ignore_for_file: deprecated_member_use, require_trailing_commas, use_if_null_to_convert_nulls_to_bools

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/core/models/farm_record.dart';
import 'package:smart_gebere/features/farm_records/greenhouse_record_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

/// Greenhouse-first presentation of the existing owner-scoped records.
/// The legacy public class name remains compatible with existing routes.
class FarmRecordsPage extends StatefulWidget {
  const FarmRecordsPage({
    this.auth,
    this.recordRepository,
    this.planRepository,
    super.key,
  });
  final FirebaseAuth? auth;
  final GreenhouseRecordRepository? recordRepository;
  final GreenhousePlanRepository? planRepository;
  @override
  State<FarmRecordsPage> createState() => _FarmRecordsPageState();
}

class _FarmRecordsPageState extends State<FarmRecordsPage> {
  late final FirebaseAuth _auth = widget.auth ?? FirebaseAuth.instance;
  late final GreenhouseRecordRepository _recordRepository =
      widget.recordRepository ?? GreenhouseRecordRepository();
  late final GreenhousePlanRepository _planRepository =
      widget.planRepository ?? GreenhousePlanRepository();
  final _search = TextEditingController();
  List<GreenhousePlan> _plans = const [];
  List<FarmRecord> _records = const [];
  String? _selectedPlanId;
  RecordType? _selectedType;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      setState(() {
        _loading = false;
        _error = 'Sign in to manage greenhouse records.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loadedPlans = await _planRepository.loadPlans(uid);
      final loadedRecords = await _recordRepository.load(uid);
      if (!mounted) return;
      setState(() {
        _plans = loadedPlans.plans;
        _records = loadedRecords;
        _loading = false;
      });
    } on Object {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = AppLocalizations.of(context)
              .message('uiCouldNotLoadGreenhouseRecords');
        });
      }
    }
  }

  List<FarmRecord> get _visibleRecords {
    final query = _search.text.trim().toLowerCase();
    return _records.where((record) {
      final planMatches =
          _selectedPlanId == null || record.greenhousePlanId == _selectedPlanId;
      final categoryMatches =
          _selectedType == null || record.type == _selectedType;
      final searchMatches = query.isEmpty ||
          record.displayTitle.toLowerCase().contains(query) ||
          record.description.toLowerCase().contains(query);
      return planMatches && categoryMatches && searchMatches;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> _edit([FarmRecord? existing]) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    if (_plans.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context)
            .message('uiCreateAGreenhousePlanBeforeAddingARecord')),
      ));
      return;
    }
    final record = await Navigator.push<FarmRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => GreenhouseRecordForm(
          plans: _plans,
          ownerUid: uid,
          initial: existing,
        ),
      ),
    );
    if (record == null) return;
    try {
      await _recordRepository.save(uid, record);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:
                Text(AppLocalizations.of(context).message('uiRecordSaved'))));
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)
              .message('uiCouldNotSaveTheRecordPleaseRetry')),
        ));
      }
    }
  }

  Future<void> _delete(FarmRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('recordsDeleteTitle')),
        content: Text(AppLocalizations.of(context).message(
            'uiDeleteThisCannotBeUndone', {'value0': record.displayTitle})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).message('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _recordRepository.delete(_auth.currentUser!.uid, record);
      await _load();
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(AppLocalizations.of(context)
                .message('uiCouldNotDeleteRecord'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF2FAF4),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _loading ? null : _edit,
          backgroundColor: const Color(0xFF138A36),
          icon: const Icon(Icons.add),
          label: Text(AppLocalizations.of(context).text('recordsAdd')),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF063C22), Color(0xFF167A39)],
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(26)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      color: Colors.white,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).farmRecords,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _load,
                      color: Colors.white,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ),
              Expanded(child: _body()),
            ],
          ),
        ),
      );

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(AppLocalizations.of(context).inlineText(_error!)),
          TextButton(
              onPressed: _load,
              child: Text(AppLocalizations.of(context).message('retry'))),
        ]),
      );
    }
    if (_plans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.warehouse_outlined,
                size: 64, color: Color(0xFF198754)),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context).message('uiNoGreenhousePlansYet'),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
                AppLocalizations.of(context)
                    .message('uiCreateAPlanBeforeRecordingGreenhouseActivity'),
                textAlign: TextAlign.center),
          ]),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<String?>(
          value: _selectedPlanId,
          decoration: _input('Greenhouse'),
          items: [
            DropdownMenuItem(
                child: Text(AppLocalizations.of(context)
                    .text('recordsAllGreenhouses'))),
            ..._plans.map(
              (plan) =>
                  DropdownMenuItem(value: plan.id, child: Text(plan.name)),
            ),
          ],
          onChanged: (value) => setState(() => _selectedPlanId = value),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _search,
          decoration: _input('Search records').copyWith(
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(AppLocalizations.of(context).text('recordsAll')),
              selected: _selectedType == null,
              onSelected: (_) => setState(() => _selectedType = null),
            ),
            ...RecordType.values.map(
              (type) => ChoiceChip(
                label: Text(
                    AppLocalizations.of(context).inlineText(type.displayName)),
                selected: _selectedType == type,
                onSelected: (_) => setState(() => _selectedType = type),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _summary(),
        const SizedBox(height: 12),
        if (_visibleRecords.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
                child:
                    Text(AppLocalizations.of(context).message('recordsEmpty'))),
          )
        else
          ..._visibleRecords.map(_recordCard),
      ],
    );
  }

  Widget _summary() {
    final now = DateTime.now();
    final thisMonth = _records
        .where((record) =>
            record.date.year == now.year && record.date.month == now.month)
        .length;
    return Row(children: [
      _summaryTile(AppLocalizations.of(context).message('uiTotalRecords'),
          '${_records.length}'),
      const SizedBox(width: 10),
      _summaryTile(
          AppLocalizations.of(context).message('uiThisMonth'), '$thisMonth'),
    ]);
  }

  Widget _summaryTile(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF126B36),
                )),
            Text(label),
          ]),
        ),
      );

  Widget _recordCard(FarmRecord record) {
    final planName = _plans
            .where((plan) => plan.id == record.greenhousePlanId)
            .map((plan) => plan.name)
            .firstOrNull ??
        AppLocalizations.of(context).message('deepLegacyunlinkedrecordbf84fc');
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE1F5E6),
          child: Icon(_icon(record.type), color: const Color(0xFF198754)),
        ),
        title: Text(record.displayTitle),
        subtitle: Text(
          AppLocalizations.of(context).inlineText(
              '$planName\n${record.date.day}/${record.date.month}/${record.date.year} • ${record.description}'),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        onTap: () => Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => GreenhouseRecordDetailsPage(
              record: record,
              greenhouseName: planName,
              onEdit: () {
                Navigator.pop(context);
                _edit(record);
              },
              onDelete: () {
                Navigator.pop(context);
                _delete(record);
              },
            ),
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') _edit(record);
            if (value == 'delete') _delete(record);
          },
          itemBuilder: (_) => [
            PopupMenuItem(
                value: 'edit',
                child:
                    Text(AppLocalizations.of(context).message('recordsEdit'))),
            PopupMenuItem(
                value: 'delete',
                child: Text(AppLocalizations.of(context).message('delete'))),
          ],
        ),
      ),
    );
  }

  IconData _icon(RecordType type) => switch (type) {
        RecordType.harvest => Icons.agriculture_outlined,
        RecordType.input => Icons.water_drop_outlined,
        RecordType.observation => Icons.visibility_outlined,
        RecordType.labor => Icons.handyman_outlined,
        RecordType.expense => Icons.receipt_long_outlined,
        RecordType.income => Icons.payments_outlined,
      };

  InputDecoration _input(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );
}

class GreenhouseRecordDetailsPage extends StatelessWidget {
  const GreenhouseRecordDetailsPage({
    required this.record,
    required this.greenhouseName,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final FarmRecord record;
  final String greenhouseName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF2FAF4),
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).message('recordsDetails')),
          backgroundColor: const Color(0xFF0B4C2C),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: AppLocalizations.of(context).message('uiEditRecord'),
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: AppLocalizations.of(context).message('uiDeleteRecord'),
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(record.displayTitle,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 18),
            _detail(
                context,
                Icons.warehouse_outlined,
                AppLocalizations.of(context).message('recordsGreenhouse'),
                greenhouseName),
            _detail(
                context,
                Icons.category_outlined,
                AppLocalizations.of(context).message('category'),
                AppLocalizations.of(context)
                    .inlineText(record.type.displayName)),
            _detail(
                context,
                Icons.calendar_today_outlined,
                AppLocalizations.of(context).message('date'),
                '${record.date.day}/${record.date.month}/${record.date.year}'),
            if (record.quantity != null)
              _detail(
                  context,
                  Icons.straighten_outlined,
                  AppLocalizations.of(context).message('quantity'),
                  '${record.quantity} ${record.unit ?? ''}'.trim()),
            const SizedBox(height: 14),
            Text(AppLocalizations.of(context).message('notes'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(record.description),
            if (record.notes?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 14),
              Text(record.notes!),
            ],
          ],
        ),
      );

  Widget _detail(
          BuildContext context, IconData icon, String label, String value) =>
      Card(
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF198754)),
          title: Text(label),
          subtitle: Text(value),
        ),
      );
}

class GreenhouseRecordForm extends StatefulWidget {
  const GreenhouseRecordForm({
    required this.plans,
    required this.ownerUid,
    this.initial,
    super.key,
  });
  final List<GreenhousePlan> plans;
  final String ownerUid;
  final FarmRecord? initial;
  @override
  State<GreenhouseRecordForm> createState() => _GreenhouseRecordFormState();
}

class _GreenhouseRecordFormState extends State<GreenhouseRecordForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _quantity = TextEditingController();
  late String _planId;
  late RecordType _type;
  late DateTime _date;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _planId = initial?.greenhousePlanId ?? widget.plans.first.id;
    _type = initial?.type ?? RecordType.observation;
    _date = initial?.date ?? DateTime.now();
    _title.text = initial?.title ?? '';
    _description.text = initial?.description ?? '';
    _quantity.text = initial?.quantity?.toString() ?? '';
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.initial == null
              ? AppLocalizations.of(context).message('uiAddGreenhouseRecord')
              : AppLocalizations.of(context).message('uiEditGreenhouseRecord')),
          backgroundColor: const Color(0xFF0B4C2C),
          foregroundColor: Colors.white,
        ),
        body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            DropdownButtonFormField<String>(
              value: _planId,
              decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)
                      .message('recordsGreenhouse')),
              items: widget.plans
                  .map((plan) =>
                      DropdownMenuItem(value: plan.id, child: Text(plan.name)))
                  .toList(),
              onChanged: (value) => setState(() => _planId = value!),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<RecordType>(
              value: _type,
              decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).message('category')),
              items: RecordType.values
                  .map((type) => DropdownMenuItem(
                      value: type,
                      child: Text(AppLocalizations.of(context)
                          .inlineText(type.displayName))))
                  .toList(),
              onChanged: (value) => setState(() => _type = value!),
            ),
            const SizedBox(height: 14),
            TextFormField(
                controller: _title,
                decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context).message('recordsTitle')),
                validator: (value) => value == null || value.trim().isEmpty
                    ? AppLocalizations.of(context).message('uiEnterATitle')
                    : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)
                        .message('uiDescriptionNotes')),
                validator: (value) => value == null || value.trim().isEmpty
                    ? AppLocalizations.of(context)
                        .message('uiEnterADescription')
                    : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)
                        .message('uiQuantityOptional'))),
            ListTile(
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(AppLocalizations.of(context).message('recordsDate')),
              subtitle: Text(AppLocalizations.of(context)
                  .inlineText('${_date.day}/${_date.month}/${_date.year}')),
              onTap: () async {
                final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now());
                if (picked != null) setState(() => _date = picked);
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF138A36)),
              child: Text(_saving
                  ? AppLocalizations.of(context).message('fcSaving')
                  : AppLocalizations.of(context).message('recordsSave')),
            ),
          ]),
        ),
      );
  void _submit() {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final plan = widget.plans.firstWhere((plan) => plan.id == _planId);
    Navigator.pop(
        context,
        FarmRecord(
          id: widget.initial?.id ?? const Uuid().v4(),
          userId: widget.ownerUid,
          greenhousePlanId: _planId,
          type: _type,
          cropName: plan.activeCrop?.name ?? '',
          title: _title.text.trim(),
          date: _date,
          description: _description.text.trim(),
          quantity: double.tryParse(_quantity.text),
          unit: _quantity.text.trim().isEmpty ? null : 'units',
          createdAt: widget.initial?.createdAt ?? now,
          updatedAt: now,
        ));
  }
}

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/fertilizer_inventory.dart';
import '../domain/fertilizer_inventory_repository.dart';
import 'inventory_barcode_scanner.dart';

class FertilizerInventoryItemDialog extends StatefulWidget {
  const FertilizerInventoryItemDialog({
    required this.repository,
    this.item,
    this.initialBarcode,
    super.key,
  });

  final FertilizerInventoryRepository repository;
  final FertilizerInventoryItem? item;
  final String? initialBarcode;

  @override
  State<FertilizerInventoryItemDialog> createState() =>
      _FertilizerInventoryItemDialogState();
}

class _FertilizerInventoryItemDialogState
    extends State<FertilizerInventoryItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _barcode;
  late final TextEditingController _quantity;
  late final TextEditingController _maximum;
  late final TextEditingController _threshold;
  late final TextEditingController _supplier;
  late final TextEditingController _price;
  late final TextEditingController _notes;
  late FertilizerInventoryCategory _category;
  late FertilizerInventoryUnit _unit;
  String? _operationId;
  String? _itemId;
  bool _saving = false;
  String? _error;

  bool get _editing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name ?? '');
    _description = TextEditingController(text: item?.description ?? '');
    _barcode = TextEditingController(
      text: item?.barcode ?? widget.initialBarcode ?? '',
    );
    _quantity = TextEditingController(text: item?.quantity.toString() ?? '0');
    _maximum =
        TextEditingController(text: item?.maximumQuantity.toString() ?? '1');
    _threshold =
        TextEditingController(text: item?.lowStockThreshold.toString() ?? '0');
    _supplier = TextEditingController();
    _price = TextEditingController(text: '0');
    _notes = TextEditingController();
    _category = item?.category ?? FertilizerInventoryCategory.fertilizer;
    _unit = item?.unit ?? FertilizerInventoryUnit.kg;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _barcode.dispose();
    _quantity.dispose();
    _maximum.dispose();
    _threshold.dispose();
    _supplier.dispose();
    _price.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {
      _operationId = null;
      _error = null;
    });
  }

  double? _number(String value) {
    final parsed = double.tryParse(value.trim());
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  String? _validateNumber(
    String? value, {
    required bool allowZero,
  }) {
    final parsed = _number(value ?? '');
    if (parsed == null || (allowZero ? parsed < 0 : parsed <= 0)) {
      return AppLocalizations.of(context)
          .text('fertilizerInventoryInvalidNumber');
    }
    return null;
  }

  String? _validateThreshold(String? value) {
    final error = _validateNumber(value, allowZero: true);
    if (error != null) return error;
    final threshold = _number(value!);
    final maximum = _number(_maximum.text);
    if (threshold != null && maximum != null && threshold > maximum) {
      return AppLocalizations.of(context)
          .text('fertilizerInventoryThresholdTooHigh');
    }
    return null;
  }

  String? _validateQuantity(String? value) =>
      _validateNumber(value, allowZero: true);

  String? _validateReferenceQuantity(String? value) =>
      _validateNumber(value, allowZero: false);

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    final quantity = _number(_quantity.text)!;
    final item = FertilizerInventoryItem(
      id: widget.item?.id ?? (_itemId ??= widget.repository.newId()),
      name: _name.text.trim(),
      description: _description.text.trim(),
      barcode: _barcode.text.trim().isEmpty
          ? null
          : normalizeInventoryBarcode(_barcode.text),
      category: _category,
      quantity: quantity,
      maximumQuantity: _number(_maximum.text)!,
      lowStockThreshold: _number(_threshold.text)!,
      unit: _unit,
      createdAt: widget.item?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    try {
      if (_editing) {
        await widget.repository.updateItem(item);
      } else {
        final operationId = _operationId ??= widget.repository.newId();
        final purchase = quantity == 0
            ? null
            : FertilizerPurchase(
                id: operationId,
                itemId: item.id,
                itemName: item.name,
                quantity: quantity,
                unit: item.unit,
                purchasedAt: DateTime.now(),
                supplier: _supplier.text.trim(),
                totalPriceLkr: _number(_price.text)!,
                notes: _notes.text.trim(),
              );
        await widget.repository.createItem(
          item,
          operationId: operationId,
          initialPurchase: purchase,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.text(
          error is FertilizerBarcodeInUse
              ? 'inventoryBarcodeInUse'
              : 'fertilizerInventorySaveFailed',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        l10n.text(
          _editing
              ? 'fertilizerInventoryEditItem'
              : 'fertilizerInventoryAddItem',
        ),
      ),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _textField(
                  _name,
                  l10n.text('fertilizerInventoryItemName'),
                  requiredField: true,
                  maxLength: 120,
                ),
                const SizedBox(height: 12),
                _textField(
                  _description,
                  l10n.text('fertilizerInventoryDescription'),
                  maxLength: 500,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<FertilizerInventoryCategory>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    labelText: l10n.text('fertilizerInventoryCategory'),
                    border: const OutlineInputBorder(),
                  ),
                  items: FertilizerInventoryCategory.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(
                            l10n.text(_categoryKey(value)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) {
                          if (value != null) {
                            _category = value;
                            _changed();
                          }
                        },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<FertilizerInventoryUnit>(
                  initialValue: _unit,
                  decoration: InputDecoration(
                    labelText: l10n.text('fertilizerInventoryUnit'),
                    border: const OutlineInputBorder(),
                  ),
                  items: FertilizerInventoryUnit.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(value.name),
                        ),
                      )
                      .toList(),
                  onChanged: _saving || _editing
                      ? null
                      : (value) {
                          if (value != null) {
                            _unit = value;
                            _changed();
                          }
                        },
                ),
                const SizedBox(height: 12),
                _textField(
                  _quantity,
                  l10n.text(
                    _editing
                        ? 'fertilizerInventoryCurrentQuantity'
                        : 'fertilizerInventoryStartingQuantity',
                  ),
                  numeric: true,
                  validator: _validateQuantity,
                ),
                const SizedBox(height: 12),
                _textField(
                  _maximum,
                  l10n.text('fertilizerInventoryReferenceQuantity'),
                  numeric: true,
                  validator: _validateReferenceQuantity,
                ),
                const SizedBox(height: 12),
                _textField(
                  _threshold,
                  l10n.text('fertilizerInventoryLowThreshold'),
                  numeric: true,
                  validator: _validateThreshold,
                ),
                if (!_editing && _number(_quantity.text) != 0) ...[
                  const SizedBox(height: 12),
                  _textField(
                    _supplier,
                    l10n.text('fertilizerInventorySupplier'),
                    maxLength: 120,
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    _price,
                    l10n.text('fertilizerInventoryTotalPrice'),
                    numeric: true,
                    validator: _validateQuantity,
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    _notes,
                    l10n.text('fertilizerInventoryNotes'),
                    maxLength: 500,
                  ),
                ],
                TextFormField(
                  key: const Key('inventory-item-barcode'),
                  controller: _barcode,
                  enabled: !_saving,
                  autocorrect: false,
                  enableSuggestions: false,
                  maxLength: 128,
                  decoration: InputDecoration(
                    labelText: l10n.text('inventoryBarcodeLabel'),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: l10n.text('inventoryScanTitle'),
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: _saving
                          ? null
                          : () async {
                              final code =
                                  await showInventoryBarcodeScanner(context);
                              if (code == null || !mounted) return;
                              _barcode.text = code;
                              _changed();
                            },
                    ),
                  ),
                  onChanged: (_) => _changed(),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    try {
                      normalizeInventoryBarcode(value);
                      return null;
                    } on FormatException {
                      return l10n.text('inventoryBarcodeInvalid');
                    }
                  },
                ),
                const SizedBox(height: 12),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : _cancel,
          child: Text(l10n.text('cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.text('save')),
        ),
      ],
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool requiredField = false,
    bool numeric = false,
    int? maxLength,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        enabled: !_saving,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        maxLength: maxLength,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          counterText: maxLength == null ? null : '',
        ),
        validator: validator ??
            (requiredField
                ? (value) => value == null || value.trim().isEmpty
                    ? AppLocalizations.of(context)
                        .text('fertilizerInventoryRequired')
                    : null
                : null),
        onChanged: (_) => _changed(),
      );

  void _cancel() => Navigator.of(context).pop(false);

  String _categoryKey(FertilizerInventoryCategory category) =>
      switch (category) {
        FertilizerInventoryCategory.fertilizer =>
          'fertilizerInventoryCategoryFertilizer',
        FertilizerInventoryCategory.growBags =>
          'fertilizerInventoryCategoryGrowBags',
        FertilizerInventoryCategory.seeds => 'fertilizerInventoryCategorySeeds',
        FertilizerInventoryCategory.dripEmitters =>
          'fertilizerInventoryCategoryDripEmitters',
        FertilizerInventoryCategory.custom =>
          'fertilizerInventoryCategoryCustom',
      };
}

class FertilizerInventoryRestockDialog extends StatefulWidget {
  const FertilizerInventoryRestockDialog({
    required this.repository,
    required this.item,
    super.key,
  });

  final FertilizerInventoryRepository repository;
  final FertilizerInventoryItem item;

  @override
  State<FertilizerInventoryRestockDialog> createState() =>
      _FertilizerInventoryRestockDialogState();
}

class _FertilizerInventoryRestockDialogState
    extends State<FertilizerInventoryRestockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _supplier = TextEditingController();
  final _price = TextEditingController(text: '0');
  final _notes = TextEditingController();
  String? _operationId;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _quantity.dispose();
    _supplier.dispose();
    _price.dispose();
    _notes.dispose();
    super.dispose();
  }

  double? _parse(String value) {
    final number = double.tryParse(value.trim());
    return number != null && number.isFinite ? number : null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    final id = _operationId ??= widget.repository.newId();
    final purchase = FertilizerPurchase(
      id: id,
      itemId: widget.item.id,
      itemName: widget.item.name,
      quantity: _parse(_quantity.text)!,
      unit: widget.item.unit,
      purchasedAt: DateTime.now(),
      supplier: _supplier.text.trim(),
      totalPriceLkr: _parse(_price.text)!,
      notes: _notes.text.trim(),
    );
    try {
      await widget.repository.restock(
        itemId: widget.item.id,
        purchase: purchase,
        operationId: id,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.text('fertilizerInventoryRestockFailed');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.text('fertilizerInventoryRestock')),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppLocalizations.of(context).inlineText(
                      '${widget.item.name} · ${widget.item.unit.name}',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _field(
                  _quantity,
                  l10n.text('fertilizerInventoryRestockQuantity'),
                  required: true,
                  positive: true,
                ),
                const SizedBox(height: 12),
                _field(_supplier, l10n.text('fertilizerInventorySupplier')),
                const SizedBox(height: 12),
                _field(
                  _price,
                  l10n.text('fertilizerInventoryTotalPrice'),
                  allowZero: true,
                ),
                const SizedBox(height: 12),
                _field(
                  _notes,
                  l10n.text('fertilizerInventoryNotes'),
                  maxLength: 500,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : _cancel,
          child: Text(l10n.text('cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.text('fertilizerInventoryRestock')),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool positive = false,
    bool allowZero = false,
    int? maxLength,
  }) =>
      TextFormField(
        controller: controller,
        enabled: !_saving,
        keyboardType: positive || allowZero
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        maxLength: maxLength,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          counterText: maxLength == null ? null : '',
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return AppLocalizations.of(context)
                .text('fertilizerInventoryRequired');
          }
          if (positive || allowZero) {
            final number = _parse(value ?? '');
            if (number == null || (positive ? number <= 0 : number < 0)) {
              return AppLocalizations.of(context)
                  .text('fertilizerInventoryInvalidNumber');
            }
          }
          if (maxLength != null && (value?.length ?? 0) > maxLength) {
            return AppLocalizations.of(context)
                .text('fertilizerInventoryInvalidNumber');
          }
          return null;
        },
        onChanged: (_) {
          _operationId = null;
          if (_error != null) setState(() => _error = null);
        },
      );

  void _cancel() => Navigator.of(context).pop(false);
}

class FertilizerInventoryDeductDialog extends StatefulWidget {
  const FertilizerInventoryDeductDialog({
    required this.repository,
    required this.item,
    super.key,
  });

  final FertilizerInventoryRepository repository;
  final FertilizerInventoryItem item;

  @override
  State<FertilizerInventoryDeductDialog> createState() =>
      _FertilizerInventoryDeductDialogState();
}

class _FertilizerInventoryDeductDialogState
    extends State<FertilizerInventoryDeductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  String? _operationId;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    final id = _operationId ??= widget.repository.newId();
    try {
      await widget.repository.deduct(
        itemId: widget.item.id,
        quantity: double.parse(_quantity.text.trim()),
        operationId: id,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.text('fertilizerInventoryDeductFailed');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.text('fertilizerInventoryDeduct')),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context).inlineText(
                      '${widget.item.name} · ${l10n.text('fertilizerInventoryAvailable')}: '
                      '${widget.item.quantity} ${widget.item.unit.name}'),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _quantity,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.text('fertilizerInventoryDeductQuantity'),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final number = double.tryParse((value ?? '').trim());
                  if (number == null ||
                      !number.isFinite ||
                      number <= 0 ||
                      number > widget.item.quantity) {
                    return l10n.text('fertilizerInventoryInvalidNumber');
                  }
                  return null;
                },
                onChanged: (_) {
                  _operationId = null;
                  if (_error != null) setState(() => _error = null);
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : _cancel,
          child: Text(l10n.text('cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.text('fertilizerInventoryDeduct')),
        ),
      ],
    );
  }

  void _cancel() => Navigator.of(context).pop(false);
}

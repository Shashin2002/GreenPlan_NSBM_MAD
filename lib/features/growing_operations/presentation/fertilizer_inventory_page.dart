import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/fertilizer_inventory.dart';
import '../domain/fertilizer_inventory_repository.dart';
import 'fertilizer_inventory_forms.dart';
import 'fertilizer_purchase_history_page.dart';
import 'fertilizer_ui_components.dart';
import 'inventory_barcode_scanner.dart';

class FertilizerInventoryPage extends StatefulWidget {
  const FertilizerInventoryPage({
    required this.repository,
    this.scanBarcode,
    super.key,
  });

  final FertilizerInventoryRepository repository;
  final Future<String?> Function(BuildContext)? scanBarcode;

  @override
  State<FertilizerInventoryPage> createState() =>
      _FertilizerInventoryPageState();
}

class _FertilizerInventoryPageState extends State<FertilizerInventoryPage> {
  StreamSubscription<String?>? _authSubscription;
  late Stream<List<FertilizerInventoryItem>> _items;
  bool _active = false;
  bool _openingDialog = false;
  final Set<String> _busyItems = {};

  @override
  void initState() {
    super.initState();
    _activate(widget.repository.isCurrentOwner);
    _authSubscription = widget.repository.authChanges.listen((uid) {
      if (!mounted) return;
      _activate(uid == widget.repository.ownerUid);
    });
  }

  void _activate(bool active) {
    _active = active && widget.repository.isCurrentOwner;
    if (_active) {
      _items = widget.repository.watchItems();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _openItemForm({
    FertilizerInventoryItem? item,
    String? barcode,
  }) async {
    if (_openingDialog || !_canAct) return;
    setState(() => _openingDialog = true);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => FertilizerInventoryItemDialog(
        repository: widget.repository,
        item: item,
        initialBarcode: barcode,
      ),
    );
    if (!mounted) return;
    setState(() => _openingDialog = false);
    if (saved ?? false) {
      _feedback(
        AppLocalizations.of(context).text(
          item == null
              ? 'fertilizerInventoryAdded'
              : 'fertilizerInventoryUpdated',
        ),
        GreenPlanFeedbackTone.success,
      );
    }
  }

  Future<void> _openRestock(FertilizerInventoryItem item) async {
    if (_openingDialog || !_canAct) return;
    setState(() => _openingDialog = true);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => FertilizerInventoryRestockDialog(
        repository: widget.repository,
        item: item,
      ),
    );
    if (!mounted) return;
    setState(() => _openingDialog = false);
    if (saved ?? false) {
      _feedback(
        AppLocalizations.of(context).text('fertilizerInventoryRestocked'),
        GreenPlanFeedbackTone.success,
      );
    }
  }

  Future<void> _openDeduct(FertilizerInventoryItem item) async {
    if (_openingDialog || !_canAct || item.quantity <= 0) return;
    setState(() => _openingDialog = true);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => FertilizerInventoryDeductDialog(
        repository: widget.repository,
        item: item,
      ),
    );
    if (!mounted) return;
    setState(() => _openingDialog = false);
    if (saved ?? false) {
      _feedback(
        AppLocalizations.of(context).text('fertilizerInventoryDeducted'),
        GreenPlanFeedbackTone.success,
      );
    }
  }

  Future<void> _delete(FertilizerInventoryItem item) async {
    if (!_canAct || _busyItems.contains(item.id)) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.text('fertilizerInventoryDeleteTitle')),
        content: Text(
          l10n
              .text('fertilizerInventoryDeleteBody')
              .replaceAll('{name}', item.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.text('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GreenPlanPopupTheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.text('delete')),
          ),
        ],
      ),
    );
    if (!mounted || !(confirmed ?? false) || !_canAct) return;
    await _runItemAction(
      item.id,
      () => widget.repository.deleteItem(item.id),
      l10n.text('fertilizerInventoryDeleted'),
    );
  }

  Future<void> _runItemAction(
    String itemId,
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (!_canAct || !_busyItems.add(itemId)) return;
    setState(() {});
    try {
      await action();
      if (!mounted || !_canAct) return;
      _feedback(successMessage, GreenPlanFeedbackTone.success);
    } on Object {
      if (!mounted) return;
      _feedback(
        AppLocalizations.of(context).text('fertilizerInventoryActionFailed'),
        GreenPlanFeedbackTone.error,
      );
    } finally {
      _busyItems.remove(itemId);
      if (mounted) setState(() {});
    }
  }

  bool get _canAct => mounted && _active && widget.repository.isCurrentOwner;

  void _feedback(String message, GreenPlanFeedbackTone tone) {
    GreenPlanPopupTheme.showSnackBar(
      context,
      message: message,
      tone: tone,
      icon: tone == GreenPlanFeedbackTone.success
          ? Icons.check_circle_outline
          : Icons.info_outline,
    );
  }

  Future<void> _scanBarcode() async {
    if (!_canAct || _openingDialog) return;
    setState(() => _openingDialog = true);
    String? code;
    var matches = <FertilizerInventoryItem>[];
    try {
      final raw =
          await (widget.scanBarcode ?? showInventoryBarcodeScanner)(context);
      if (!mounted || !_canAct || raw == null) return;
      code = normalizeInventoryBarcode(raw);
      final latest = await widget.repository
          .watchItems()
          .first
          .timeout(const Duration(seconds: 15));
      if (!mounted || !_canAct) return;
      matches = latest.where((item) => item.barcode == code).toList();
    } on Object {
      if (mounted && _canAct) {
        _feedback(
          AppLocalizations.of(context).text('inventoryBarcodeLookupError'),
          GreenPlanFeedbackTone.info,
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _openingDialog = false);
    }
    if (!mounted || !_canAct) return;
    if (matches.length > 1) {
      _feedback(
        AppLocalizations.of(context).text('inventoryBarcodeInUse'),
        GreenPlanFeedbackTone.info,
      );
    } else if (matches.length == 1) {
      await _openRestock(matches.single);
    } else {
      await _openItemForm(barcode: code);
    }
  }

  void _openHistory() {
    if (!_canAct) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FertilizerPurchaseHistoryPage(
          repository: widget.repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: FertilizerUiTheme.pageBackground,
      appBar: AppBar(
        title: Text(l10n.text('fertilizerInventoryTitle')),
        backgroundColor: FertilizerUiTheme.darkGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: l10n.text('fertilizerInventoryPurchaseHistory'),
            onPressed: _canAct ? _openHistory : null,
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          IconButton(
            tooltip: l10n.text('fertilizerInventoryBarcodeAction'),
            onPressed: _canAct && !_openingDialog ? _scanBarcode : null,
            icon: const Icon(Icons.qr_code_scanner),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: !_active
                ? _messageState(
                    icon: Icons.lock_outline,
                    message: l10n.text('fertilizerInventorySignIn'),
                  )
                : StreamBuilder<List<FertilizerInventoryItem>>(
                    stream: _items,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        final restricted =
                            snapshot.error is FirebaseException &&
                                (snapshot.error! as FirebaseException).code ==
                                    'permission-denied';
                        return _messageState(
                          icon: restricted
                              ? Icons.lock_outline
                              : Icons.cloud_off_outlined,
                          message: l10n.text(
                            restricted
                                ? 'fertilizerInventoryRulesBlocked'
                                : 'fertilizerInventoryLoadFailed',
                          ),
                          action: TextButton.icon(
                            onPressed: () => setState(
                              () => _items = widget.repository.watchItems(),
                            ),
                            icon: const Icon(Icons.refresh),
                            label: Text(l10n.text('retry')),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      return _inventoryContent(snapshot.data!);
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Widget _inventoryContent(List<FertilizerInventoryItem> items) {
    final l10n = AppLocalizations.of(context);
    final inStock = items
        .where((item) => item.status == FertilizerStockStatus.inStock)
        .length;
    final low =
        items.where((item) => item.status == FertilizerStockStatus.low).length;
    final out =
        items.where((item) => item.status == FertilizerStockStatus.out).length;
    final lowOrOut = low + out;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final itemCardWidth = width < 680 ? width : (width - 20) / 2;
        final summaryCardWidth = width >= 760
            ? (width - 24) / 3
            : width >= 480
                ? (width - 12) / 2
                : width;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width < 520 ? width : 420,
                  child: Text(
                    l10n.text('fertilizerInventorySubtitle'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: FertilizerUiTheme.darkGreen,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed:
                          _canAct && !_openingDialog ? _scanBarcode : null,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(
                        l10n.text('inventoryScanTitle'),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed:
                          _canAct && !_openingDialog ? _openItemForm : null,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.text('fertilizerInventoryAddStock')),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _summaryCard(
                  width: summaryCardWidth,
                  title: l10n.text('fertilizerInventoryInStock'),
                  count: inStock,
                  icon: Icons.inventory_2_outlined,
                  color: FertilizerUiTheme.darkGreen,
                ),
                _summaryCard(
                  width: summaryCardWidth,
                  title: l10n.text('fertilizerInventoryLow'),
                  count: low,
                  icon: Icons.warning_amber_rounded,
                  color: const Color(0xFFB9680B),
                ),
                _summaryCard(
                  width: summaryCardWidth,
                  title: l10n.text('fertilizerInventoryOut'),
                  count: out,
                  icon: Icons.remove_shopping_cart_outlined,
                  color: const Color(0xFFB3261E),
                ),
              ],
            ),
            if (lowOrOut > 0) ...[
              const SizedBox(height: 18),
              _lowStockWarning(lowOrOut),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.text('fertilizerInventoryItemsHeading'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: FertilizerUiTheme.darkGreen,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _canAct ? _openHistory : null,
                  icon: const Icon(Icons.history),
                  label: Text(l10n.text('fertilizerInventoryPurchaseHistory')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              _emptyState()
            else
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: items
                    .map(
                      (item) => SizedBox(
                        width: itemCardWidth,
                        child: _inventoryCard(item),
                      ),
                    )
                    .toList(),
              ),
          ],
        );
      },
    );
  }

  Widget _summaryCard({
    required double width,
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) =>
      SizedBox(
        width: width,
        child: FertilizerSurfaceCard(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: FertilizerUiTheme.secondaryText,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      AppLocalizations.of(context).inlineText('$count'),
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: FertilizerUiTheme.bodyText,
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _lowStockWarning(int count) {
    final l10n = AppLocalizations.of(context);
    return FertilizerSurfaceCard(
      color: const Color(0xFFFFF6E8),
      borderColor: const Color(0xFFF0D7A6),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFFB9680B)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n
                  .text('fertilizerInventoryLowWarning')
                  .replaceAll('{count}', '$count'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF62430E),
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inventoryCard(FertilizerInventoryItem item) {
    final l10n = AppLocalizations.of(context);
    final busy = _busyItems.contains(item.id);
    final color = switch (item.status) {
      FertilizerStockStatus.inStock => FertilizerUiTheme.primary,
      FertilizerStockStatus.low => const Color(0xFFB9680B),
      FertilizerStockStatus.out => const Color(0xFFB3261E),
    };
    final statusLabel = switch (item.status) {
      FertilizerStockStatus.inStock =>
        l10n.text('fertilizerInventoryStatusInStock'),
      FertilizerStockStatus.low => l10n.text('fertilizerInventoryStatusLow'),
      FertilizerStockStatus.out => l10n.text('fertilizerInventoryStatusOut'),
    };

    return FertilizerSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3E8),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  item.category == FertilizerInventoryCategory.fertilizer
                      ? Icons.eco_outlined
                      : Icons.inventory_2_outlined,
                  color: FertilizerUiTheme.darkGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: FertilizerUiTheme.bodyText,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      l10n.text(_categoryKey(item.category)),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: FertilizerUiTheme.secondaryText,
                          ),
                    ),
                  ],
                ),
              ),
              _statusPill(statusLabel, color),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              item.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: FertilizerUiTheme.secondaryText,
                  ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.text('fertilizerInventoryCurrentQuantity'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: FertilizerUiTheme.secondaryText,
                      ),
                ),
              ),
              Text(
                AppLocalizations.of(context).inlineText(
                  '${_quantity(item.quantity)} / ${_quantity(item.maximumQuantity)} ${item.unit.name}',
                ),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: FertilizerUiTheme.bodyText,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 9,
              backgroundColor: const Color(0xFFE7EDE5),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              semanticsLabel: l10n.text('fertilizerInventoryStockLevel'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)
                .inlineText('${l10n.text('fertilizerInventoryLowThreshold')}: '
                    '${_quantity(item.lowStockThreshold)} ${item.unit.name}'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: FertilizerUiTheme.secondaryText,
                ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: busy || _openingDialog
                    ? null
                    : () => _openItemForm(item: item),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(l10n.text('fertilizerInventoryEdit')),
              ),
              TextButton.icon(
                onPressed:
                    busy || _openingDialog ? null : () => _openRestock(item),
                icon: const Icon(Icons.add_shopping_cart_outlined, size: 18),
                label: Text(l10n.text('fertilizerInventoryRestock')),
              ),
              TextButton.icon(
                onPressed: busy || _openingDialog || item.quantity <= 0
                    ? null
                    : () => _openDeduct(item),
                icon: const Icon(Icons.remove_circle_outline, size: 18),
                label: Text(l10n.text('fertilizerInventoryDeduct')),
              ),
              IconButton(
                tooltip: l10n.text('delete'),
                onPressed: busy ? null : () => _delete(item),
                color: GreenPlanPopupTheme.error,
                icon: busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _emptyState() {
    final l10n = AppLocalizations.of(context);
    return FertilizerSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 44,
            color: FertilizerUiTheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.text('fertilizerInventoryEmptyTitle'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: FertilizerUiTheme.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.text('fertilizerInventoryEmptyBody'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: FertilizerUiTheme.secondaryText,
                ),
          ),
        ],
      ),
    );
  }

  Widget _messageState({
    required IconData icon,
    required String message,
    Widget? action,
  }) =>
      Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: FertilizerSurfaceCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 42,
                    color: FertilizerUiTheme.darkGreen,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: FertilizerUiTheme.bodyText,
                          height: 1.5,
                        ),
                  ),
                  if (action != null) ...[
                    const SizedBox(height: 12),
                    action,
                  ],
                ],
              ),
            ),
          ),
        ),
      );

  String _quantity(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';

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

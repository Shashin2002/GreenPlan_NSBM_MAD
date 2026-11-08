import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/fertilizer_inventory.dart';
import '../domain/fertilizer_inventory_repository.dart';
import 'fertilizer_ui_components.dart';

class FertilizerPurchaseHistoryPage extends StatelessWidget {
  const FertilizerPurchaseHistoryPage({
    required this.repository,
    super.key,
  });

  final FertilizerInventoryRepository repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: FertilizerUiTheme.pageBackground,
      appBar: AppBar(
        title: Text(l10n.text('fertilizerInventoryPurchaseHistory')),
        backgroundColor: FertilizerUiTheme.darkGreen,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: StreamBuilder<List<FertilizerPurchase>>(
              stream: repository.watchPurchases(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.text('fertilizerInventoryHistoryFailed'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final purchases = snapshot.data!;
                if (purchases.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: FertilizerSurfaceCard(
                        child: Text(
                          l10n.text('fertilizerInventoryHistoryEmpty'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                }
                final dateFormat = DateFormat.yMMMd(l10n.locale.toString());
                final currency = NumberFormat.currency(
                  locale: l10n.locale.toString(),
                  name: 'LKR',
                  symbol: 'LKR ',
                  decimalDigits: 2,
                );
                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: purchases.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final purchase = purchases[index];
                    return FertilizerSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.receipt_long_outlined,
                                color: FertilizerUiTheme.darkGreen,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  purchase.itemName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: FertilizerUiTheme.darkGreen,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              Text(
                                dateFormat.format(purchase.purchasedAt),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: FertilizerUiTheme.secondaryText,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 20,
                            runSpacing: 8,
                            children: [
                              _detail(
                                context,
                                l10n.text('fertilizerInventoryQuantity'),
                                '${_quantity(purchase.quantity)} ${purchase.unit.name}',
                              ),
                              _detail(
                                context,
                                l10n.text('fertilizerInventorySupplier'),
                                purchase.supplier.isEmpty
                                    ? l10n.text('notAvailable')
                                    : purchase.supplier,
                              ),
                              _detail(
                                context,
                                l10n.text('fertilizerInventoryTotalPrice'),
                                currency.format(purchase.totalPriceLkr),
                              ),
                            ],
                          ),
                          if (purchase.notes.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              purchase.notes,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: FertilizerUiTheme.secondaryText,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _detail(BuildContext context, String label, String value) => SizedBox(
        width: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: FertilizerUiTheme.secondaryText,
                  ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: FertilizerUiTheme.bodyText,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      );

  String _quantity(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';
}

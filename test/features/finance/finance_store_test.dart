import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/finance/finance_export.dart';
import 'package:smart_gebere/features/finance/finance_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<FinanceStore> ledger() async {
    final store = FinanceStore('farmer-a');
    await store.load();
    await store.commit(
      newBuyers: [
        {'id': 'b', 'name': 'Market'},
      ],
      newHarvests: [
        {
          'id': 'h',
          'crop': 'Tomato',
          'weight': 20.0,
          'date': '2026-10-01T00:00:00',
        }
      ],
    );
    return store;
  }

  FinanceRow sale(
    String id,
    double weight, {
    bool draft = false,
    String status = 'Paid now',
  }) =>
      {
        'id': id,
        'harvestId': 'h',
        'buyerId': 'b',
        'crop': 'Tomato',
        'weight': weight,
        'rate': 670.0,
        'date': '2026-10-04T09:20:00',
        'draft': draft,
        'status': status,
        'method': 'Cash',
        'notes': '',
      };

  test('ledger survives reload and is isolated by account', () async {
    final store = await ledger();
    await store.saveSale(sale('s', 18));
    final restored = FinanceStore('farmer-a');
    await restored.load();
    expect(FinanceStore.amount(restored.sales.single), 12060);
    expect(restored.buyerName('b'), 'Market');
    final other = FinanceStore('farmer-b');
    await other.load();
    expect(other.sales, isEmpty);
  });
  test('rejects overselling and editing excludes the original sale quantity',
      () async {
    final store = await ledger();
    await store.saveSale(sale('s', 18));
    await expectLater(store.saveSale(sale('s2', 3)), throwsStateError);
    await store.saveSale(sale('s', 20));
    expect(store.available(store.harvests.single), 0);
    expect(store.sales.length, 1);
  });
  test('drafts do not reserve inventory or inflate reports', () async {
    final store = await ledger();
    await store.saveSale(sale('draft', 18, draft: true));
    expect(store.available(store.harvests.single), 20);
    expect(store.between(DateTime(2026, 10), DateTime(2026, 11)), isEmpty);
    await store.saveSale(sale('real', 10));
    await expectLater(store.saveSale(sale('draft', 18)), throwsStateError);
  });
  test('period boundaries and pending payments retain their status', () async {
    final store = await ledger();
    await store.saveSale(sale('s', 10, status: 'Pending'));
    expect(
      store
          .between(DateTime(2026, 10, 4), DateTime(2026, 10, 5))
          .single['status'],
      'Pending',
    );
    expect(store.between(DateTime(2026, 10, 5), DateTime(2026, 11)), isEmpty);
    await store.saveSale(sale('s', 10));
    expect(store.sales.single['status'], 'Paid now');
  });
  test('rejects non-finite and negative quantities', () async {
    final store = await ledger();
    for (final weight in [double.nan, double.infinity, -1.0, 0.0]) {
      await expectLater(store.saveSale(sale('s', weight)), throwsStateError);
    }
  });
  test('PDF has a valid cross reference table and paginates long reports', () {
    final bytes =
        financePdf(List.generate(100, (i) => 'Row $i (Tomato) \\ paid'));
    final text = ascii.decode(bytes);
    expect(text, contains('/Count 3'));
    final xref =
        int.parse(RegExp(r'startxref\n(\d+)').firstMatch(text)!.group(1)!);
    expect(text.substring(xref), startsWith('xref'));
    final lines = text.substring(xref).split('\n');
    for (var i = 3;
        i < lines.length && RegExp(r'^\d{10} 00000 n').hasMatch(lines[i]);
        i++) {
      final offset = int.parse(lines[i].substring(0, 10));
      expect(text.substring(offset), startsWith('${i - 2} 0 obj'));
    }
    expect(text, contains(r'\(Tomato\)'));
    expect(csvCell('Buyer "A", Kandy'), '"Buyer ""A"", Kandy"');
  });
}

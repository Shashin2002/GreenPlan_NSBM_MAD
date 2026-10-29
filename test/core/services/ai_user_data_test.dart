import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/core/services/ai_user_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('loads only the requested account ledger and sees updated records',
      () async {
    SharedPreferences.setMockInitialValues({
      'greenplan.finance.v1.account-a': jsonEncode({
        'sales': [
          {'weight': 2, 'rate': 100}
        ],
      }),
      'greenplan.finance.v1.account-b': jsonEncode({
        'sales': [
          {'weight': 3, 'rate': 500}
        ],
      }),
    });
    final first = await AiUserData.load('account-a');
    expect(first['finance']['allTimeRecordedSalesLkr'], 200);
    final second = await AiUserData.load('account-b');
    expect(second['finance']['allTimeRecordedSalesLkr'], 1500);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'greenplan.finance.v1.account-a',
        jsonEncode({
          'sales': [
            {'weight': 4, 'rate': 100}
          ],
        }));
    final refreshed = await AiUserData.load('account-a');
    expect(refreshed['finance']['allTimeRecordedSalesLkr'], 400);
    final absent = await AiUserData.load('unknown-account');
    expect(absent['finance']['status'], 'no_saved_ledger');
  });
  test('finance totals exclude drafts and do not disclose contact details', () {
    final snapshot = AiUserData.summarizeFinance({
      'sales': [
        {'weight': 10, 'rate': 200, 'buyerPhone': 'private-phone'},
        {'weight': 99, 'rate': 900, 'draft': true},
      ],
      'harvests': [
        {'weight': 15}
      ],
      'expenses': [
        {'amount': 500, 'description': 'private-note'}
      ],
      'buyers': [
        {'name': 'private-name', 'phone': 'private-phone'}
      ],
    });
    expect(snapshot['allTimeRecordedSalesLkr'], 2000);
    expect(snapshot['recordedSalesMinusExpensesLkr'], 1500);
    expect(snapshot['harvestKg'], 15);
    expect(snapshot['saleCount'], 1);
    expect(jsonEncode(snapshot), isNot(contains('private-')));
  });
  test('totals cover all records even when model detail is capped', () {
    final snapshot = AiUserData.summarizeFinance({
      'demo': true,
      'sales': List.generate(101, (_) => {'weight': 1, 'rate': 10}),
    });
    expect(snapshot['allTimeRecordedSalesLkr'], 1010);
    expect(snapshot['sales'], hasLength(100));
    expect(snapshot['detailsTruncated'], isTrue);
    expect(snapshot['demo'], isTrue);
  });
  test('unowned ledger is never exposed as an account', () async {
    expect(await AiUserData.load('local'), {'status': 'signed_out'});
    expect(await AiUserData.load(''), {'status': 'signed_out'});
  });
}

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reads only an authenticated account's records. Never uses shared Hive caches
/// or the unowned "local" finance ledger as a substitute for that account.
class AiUserData {
  static double number(Object? value) =>
      value is num && value.isFinite ? value.toDouble() : 0;

  static Map<String, dynamic> select(
    Map<dynamic, dynamic> data,
    List<String> keys,
  ) =>
      {
        for (final key in keys)
          if (data[key] is String || data[key] is num || data[key] is bool)
            key: data[key] is String
                ? (data[key] as String).substring(
                    0,
                    (data[key] as String).length.clamp(0, 300),
                  )
                : data[key],
      };

  static Map<String, dynamic> summarizeFinance(Map<String, dynamic> data) {
    List<Map<dynamic, dynamic>> rows(String key) =>
        (data[key] as List? ?? []).whereType<Map<dynamic, dynamic>>().toList();
    final sales = rows('sales').where((row) => row['draft'] != true).toList();
    final harvests = rows('harvests');
    final expenses = rows('expenses');
    final revenue = sales.fold<double>(
      0,
      (sum, row) => sum + number(row['weight']) * number(row['rate']),
    );
    final costs =
        expenses.fold<double>(0, (sum, row) => sum + number(row['amount']));
    return {
      'status': 'available',
      'source': 'account-scoped device ledger',
      'demo': data['demo'] == true,
      'currency': 'LKR',
      'allTimeRecordedSalesLkr': revenue,
      'allTimeRecordedExpensesLkr': costs,
      'recordedSalesMinusExpensesLkr': revenue - costs,
      'harvestKg':
          harvests.fold<double>(0, (sum, row) => sum + number(row['weight'])),
      'saleCount': sales.length,
      'harvestCount': harvests.length,
      'expenseCount': expenses.length,
      'buyerCount': rows('buyers').length,
      'detailLimit': 100,
      'sales': sales
          .take(100)
          .map(
            (row) => select(
              row,
              ['crop', 'date', 'weight', 'rate', 'status', 'paymentStatus'],
            ),
          )
          .toList(),
      'harvests': harvests
          .take(100)
          .map((row) => select(row, ['crop', 'date', 'weight']))
          .toList(),
      'expenses': expenses
          .take(100)
          .map((row) => select(row, ['date', 'category', 'amount']))
          .toList(),
      'detailsTruncated':
          sales.length > 100 || harvests.length > 100 || expenses.length > 100,
    };
  }

  static Future<Map<String, dynamic>> load(String uid) async {
    if (uid.isEmpty || uid == 'local') return {'status': 'signed_out'};
    final result = <String, dynamic>{
      'asOfUtc': DateTime.now().toUtc().toIso8601String(),
      'scope': 'current signed-in account only',
    };
    await Future.wait<void>([
      (() async {
        try {
          final raw = (await SharedPreferences.getInstance())
              .getString('greenplan.finance.v1.$uid');
          result['finance'] = raw == null
              ? {'status': 'no_saved_ledger'}
              : summarizeFinance(jsonDecode(raw) as Map<String, dynamic>);
        } on Object {
          result['finance'] = {'status': 'unavailable'};
        }
      })(),
      (() async {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('Farmers')
              .doc(uid)
              .get()
              .timeout(const Duration(seconds: 5));
          final data = doc.data();
          final crops = (data?['crops'] as List? ?? [])
              .whereType<Map<dynamic, dynamic>>()
              .toList();
          final fields = (data?['fields'] as List? ?? [])
              .whereType<Map<dynamic, dynamic>>()
              .toList();
          result['farm'] = {
            'status': doc.exists ? 'available' : 'no_saved_farm',
            'cached': doc.metadata.isFromCache,
            'cropCount': crops.length,
            'fieldCount': fields.length,
            'crops': crops
                .take(30)
                .map(
                  (crop) => {
                    ...select(
                      crop,
                      ['name', 'startDate', 'plantingDate', 'status'],
                    ),
                    'weeks': (crop['weeks'] as List? ?? []).length,
                    'taskCount': (crop['weeks'] as List? ?? [])
                        .whereType<Map<dynamic, dynamic>>()
                        .fold<int>(
                          0,
                          (sum, week) =>
                              sum + (week['tasks'] as List? ?? []).length,
                        ),
                  },
                )
                .toList(),
            'fields': fields
                .take(30)
                .map(
                  (field) => select(
                    field,
                    ['name', 'area', 'areaHectares', 'areaUnit', 'soilType'],
                  ),
                )
                .toList(),
            'detailsTruncated': crops.length > 30 || fields.length > 30,
          };
        } on Object {
          result['farm'] = {'status': 'unavailable'};
        }
      })(),
    ]);
    return result;
  }
}

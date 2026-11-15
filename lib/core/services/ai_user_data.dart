import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'offline_storage.dart';
import 'weather_service.dart';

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
          if (data[key] is String ||
              (data[key] is num && (data[key] as num).isFinite) ||
              data[key] is bool)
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
      (total, row) => total + number(row['weight']) * number(row['rate']),
    );
    final costs =
        expenses.fold<double>(0, (total, row) => total + number(row['amount']));
    return {
      'status': 'available',
      'source': 'account-scoped device ledger',
      'demo': data['demo'] == true,
      'currency': 'LKR',
      'allTimeRecordedSalesLkr': revenue,
      'allTimeRecordedExpensesLkr': costs,
      'recordedSalesMinusExpensesLkr': revenue - costs,
      'harvestKg': harvests.fold<double>(
        0,
        (total, row) => total + number(row['weight']),
      ),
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

  static Map<String, dynamic> summarizeGreenhouses(
    Iterable<Map<dynamic, dynamic>> plans,
    String uid,
  ) {
    final owned = plans.where((plan) => plan['ownerUid'] == uid).toList();
    return {
      'status': owned.isEmpty ? 'no_saved_plans' : 'available',
      'count': owned.length,
      'detailsTruncated': owned.length > 20,
      'plans': owned
          .take(20)
          .map(
            (plan) => {
              ...select(plan, [
                'name',
                'lengthMeters',
                'widthMeters',
                'heightMeters',
                'budgetLkr',
                'orientation',
                'irrigationMethod',
                'updatedAt',
              ]),
              if (plan['layout'] is Map<dynamic, dynamic>)
                'layout': select(plan['layout'] as Map<dynamic, dynamic>, [
                  'rows',
                  'columns',
                  'tiers',
                  'plantSpacingMeters',
                  'rowSpacingMeters',
                ]),
              if (plan['location'] is Map<dynamic, dynamic>)
                'location': select(
                  plan['location'] as Map<dynamic, dynamic>,
                  ['climateZone', 'waterSource'],
                ),
              if (plan['activeCrop'] is Map<dynamic, dynamic>)
                'activeCrop': select(
                  plan['activeCrop'] as Map<dynamic, dynamic>,
                  ['name', 'plantedAt', 'durationDays', 'endedAt'],
                ),
              'materials': (plan['materials'] as List? ?? [])
                  .whereType<Map<dynamic, dynamic>>()
                  .take(30)
                  .map(
                    (row) => select(
                      row,
                      ['name', 'quantity', 'unit', 'unitCostLkr'],
                    ),
                  )
                  .toList(),
            },
          )
          .toList(),
    };
  }

  static Future<Map<String, dynamic>> load(
    String uid, {
    FirebaseFirestore? firestore,
    Future<Map<String, dynamic>> Function(double latitude, double longitude)?
        weatherLoader,
  }) async {
    if (uid.isEmpty || uid == 'local') return {'status': 'signed_out'};
    final result = <String, dynamic>{
      'asOfUtc': DateTime.now().toUtc().toIso8601String(),
      'scope': 'current signed-in account only',
    };
    var remoteGreenhouses = <Map<dynamic, dynamic>>[];
    var farmReadSucceeded = false;
    Map<String, dynamic>? profile;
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
          final doc = await (firestore ?? FirebaseFirestore.instance)
              .collection('Farmers')
              .doc(uid)
              .get()
              .timeout(const Duration(seconds: 5));
          final data = doc.data();
          farmReadSucceeded = true;
          remoteGreenhouses = (data?['greenhousePlans'] as List? ?? [])
              .whereType<Map<dynamic, dynamic>>()
              .toList();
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
                    'schedule': (crop['weeks'] as List? ?? [])
                        .whereType<Map<dynamic, dynamic>>()
                        .take(12)
                        .map(
                          (week) => {
                            ...select(week, ['week', 'stage']),
                            'dateRange': (week['date_range'] as List? ?? [])
                                .take(2)
                                .map((value) => value.toString())
                                .toList(),
                            'tasks': (week['tasks'] as List? ?? [])
                                .take(12)
                                .map(
                                  (value) => value.toString().substring(
                                        0,
                                        value.toString().length.clamp(0, 200),
                                      ),
                                )
                                .toList(),
                            'completedTaskCount':
                                (week['completedTasks'] as List? ?? []).length,
                          },
                        )
                        .toList(),
                    'taskCount': (crop['weeks'] as List? ?? [])
                        .whereType<Map<dynamic, dynamic>>()
                        .fold<int>(
                          0,
                          (total, week) =>
                              total + (week['tasks'] as List? ?? []).length,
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
      (() async {
        try {
          final doc = await (firestore ?? FirebaseFirestore.instance)
              .collection('farmers')
              .doc(uid)
              .get()
              .timeout(const Duration(seconds: 5));
          profile = doc.data();
          result['farmProfile'] = {
            'status': doc.exists ? 'available' : 'no_saved_profile',
            if (profile != null)
              ...select(profile!, [
                'region',
                'zone',
                'farmSizeHectares',
                'soilType',
                'irrigationType',
                'hasAccessToWater',
                'farmingType',
                'usesChemicalFertilizers',
                'usesOrganic',
              ]),
          };
        } on Object {
          result['farmProfile'] = {'status': 'unavailable'};
        }
      })(),
      for (final section in ['harvests', 'records', 'plots'])
        (() async {
          try {
            final query = await (firestore ?? FirebaseFirestore.instance)
                .collection('farmers')
                .doc(uid)
                .collection(section)
                .limit(101)
                .get()
                .timeout(const Duration(seconds: 5));
            final rows = query.docs
                .map((doc) => doc.data())
                .where((row) => row['userId'] == null || row['userId'] == uid)
                .toList();
            result[section == 'records' ? 'farmRecords' : section] = {
              'status': 'available',
              'detailsTruncated': query.docs.length > 100,
              'returnedCount': rows.take(100).length,
              'records': rows
                  .take(100)
                  .map(
                    (row) => {
                      ...select(row, [
                        'type',
                        'name',
                        'cropName',
                        'cropType',
                        'plotName',
                        'weightKg',
                        'harvestQuantity',
                        'area',
                        'areaHectares',
                        'soilType',
                        'irrigationType',
                        'status',
                        'quality',
                        'grade',
                        'quantity',
                        'unit',
                      ]),
                      for (final key in ['date', 'dateTime', 'createdAt'])
                        if (row[key] is Timestamp)
                          key:
                              (row[key] as Timestamp).toDate().toIso8601String()
                        else if (row[key] is String)
                          key: row[key],
                    },
                  )
                  .toList(),
            };
          } on Object {
            result[section == 'records' ? 'farmRecords' : section] = {
              'status': 'unavailable',
            };
          }
        })(),
    ]);
    final localPlans = <Map<dynamic, dynamic>>[];
    try {
      final cached = OfflineStorage.get(
        OfflineStorage.farmRecordsBox,
        'greenhouse_plans_$uid',
      );
      if (cached?['ownerUid'] == uid) {
        localPlans.addAll(
          (cached?['plans'] as List? ?? []).whereType<Map<dynamic, dynamic>>(),
        );
      }
    } on Object {/* A device cache may not be initialized. */}
    final merged = <String, Map<dynamic, dynamic>>{};
    for (final plan in [...remoteGreenhouses, ...localPlans]) {
      if (plan['ownerUid'] != uid || plan['id'] is! String) continue;
      final id = plan['id'] as String;
      final previous = merged[id];
      final updated = DateTime.tryParse('${plan['updatedAt']}');
      final oldUpdated = DateTime.tryParse('${previous?['updatedAt']}');
      if (previous == null ||
          (updated != null &&
              (oldUpdated == null || updated.isAfter(oldUpdated)))) {
        merged[id] = plan;
      }
    }
    result['greenhouses'] = summarizeGreenhouses(merged.values, uid);
    if (!farmReadSucceeded && merged.isEmpty) {
      result['greenhouses'] = {'status': 'unavailable'};
    }
    result['weather'] = {'status': 'no_saved_farm_coordinates'};
    final latitude = profile?['latitude'];
    final longitude = profile?['longitude'];
    if (latitude is num &&
        longitude is num &&
        latitude.isFinite &&
        longitude.isFinite) {
      try {
        final weather = await (weatherLoader ??
            (WeatherService.instance.getWeatherAtCoordinates))(
          latitude.toDouble(),
          longitude.toDouble(),
        ).timeout(const Duration(seconds: 5));
        result['weather'] = {
          'status': 'available',
          'locationSource': 'saved farm profile coordinates',
          'retrievedAtUtc': DateTime.now().toUtc().toIso8601String(),
          'condition': weather['condition'],
          if (weather['current'] is Map<dynamic, dynamic>)
            'current': select(weather['current'] as Map<dynamic, dynamic>, [
              'time',
              'temperature_2m',
              'relative_humidity_2m',
              'humidity',
              'precipitation',
              'wind_speed_10m',
              'wind_speed',
              'weather_code',
            ]),
        };
      } on Object {
        result['weather'] = {'status': 'unavailable'};
      }
    }
    return result;
  }
}

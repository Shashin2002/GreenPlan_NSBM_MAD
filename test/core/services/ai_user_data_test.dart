import 'dart:convert';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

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
          {'weight': 2, 'rate': 100},
        ],
      }),
      'greenplan.finance.v1.account-b': jsonEncode({
        'sales': [
          {'weight': 3, 'rate': 500},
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
          {'weight': 4, 'rate': 100},
        ],
      }),
    );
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
        {'weight': 15},
      ],
      'expenses': [
        {'amount': 500, 'description': 'private-note'},
      ],
      'buyers': [
        {'name': 'private-name', 'phone': 'private-phone'},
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
  test(
      'advisor reads owned greenhouse, schedule, harvest and saved-location weather',
      () async {
    SharedPreferences.setMockInitialValues({});
    final db = FakeFirebaseFirestore();
    await db.collection('Farmers').doc('a').set({
      'greenhousePlans': [
        {
          'id': 'g1',
          'ownerUid': 'a',
          'name': 'Tomato House',
          'lengthMeters': 12,
          'widthMeters': 6,
          'landPhotoPreviewBase64': 'private-photo',
          'layout': {'rows': 4, 'columns': 20, 'tiers': 1},
          'activeCrop': {'name': 'Tomato', 'durationDays': 90},
        },
        {'id': 'g2', 'ownerUid': 'b', 'name': 'private-other-account'},
      ],
      'crops': [
        {
          'name': 'Tomato',
          'weeks': [
            {
              'week': 1,
              'stage': 'Nursery',
              'tasks': ['Water seedlings'],
              'completedTasks': [0],
              'date_range': ['2026-11-01', '2026-11-07'],
            }
          ],
        }
      ],
    });
    await db.collection('farmers').doc('a').set({
      'latitude': 6.9,
      'longitude': 79.9,
      'soilType': 'Loam',
      'phoneNumber': 'private-phone',
    });
    await db
        .collection('farmers')
        .doc('a')
        .collection('harvests')
        .doc('h')
        .set({
      'userId': 'a',
      'cropName': 'Tomato',
      'weightKg': 23,
      'buyerPhone': 'private-buyer',
    });
    var weatherCalls = 0;
    final result = await AiUserData.load(
      'a',
      firestore: db,
      weatherLoader: (lat, lon) async {
        weatherCalls++;
        expect(lat, 6.9);
        expect(lon, 79.9);
        return {
          'condition': 'Rain',
          'current': {'temperature_2m': 27, 'precipitation': 2},
        };
      },
    );
    expect(result['greenhouses']['count'], 1);
    expect(result['greenhouses']['plans'][0]['lengthMeters'], 12);
    expect(
      result['farm']['crops'][0]['schedule'][0]['tasks'],
      ['Water seedlings'],
    );
    expect(result['harvests']['records'][0]['weightKg'], 23);
    expect(result['farmProfile']['soilType'], 'Loam');
    expect(result['weather']['current']['temperature_2m'], 27);
    expect(weatherCalls, 1);
    expect(jsonEncode(result), isNot(contains('private-')));
    final other = await AiUserData.load('b', firestore: db);
    expect(other['greenhouses']['count'], 0);
    expect(other['harvests']['records'], isEmpty);
    expect(other['weather']['status'], 'no_saved_farm_coordinates');
  });

  test('missing weather is unavailable and never a zero reading', () async {
    SharedPreferences.setMockInitialValues({});
    final db = FakeFirebaseFirestore();
    await db
        .collection('farmers')
        .doc('a')
        .set({'latitude': 7, 'longitude': 80});
    final result = await AiUserData.load(
      'a',
      firestore: db,
      weatherLoader: (lat, lon) async => throw StateError('offline'),
    );
    expect(result['weather'], {'status': 'unavailable'});
  });
}

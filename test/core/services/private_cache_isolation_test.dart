import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/core/services/private_cache_session.dart';
import 'package:smart_gebere/features/ai_doctor/disease_history_repository.dart';
import 'package:smart_gebere/features/farm_profile/farm_profile_repository.dart';

import 'private_cache_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late TestCacheAuth auth;
  late PrivateCacheSession session;
  late FakeFirebaseFirestore firestore;

  setUp(() async {
    directory = await openPrivateCacheTestStorage();
    auth = TestCacheAuth('a');
    session = auth.session();
    firestore = FakeFirebaseFirestore();
  });
  tearDown(() async {
    session.dispose();
    await auth.changes.close();
    await closePrivateCacheTestStorage(directory);
  });

  test('farm profile create/read, logout, B isolation and A recovery',
      () async {
    final repo = FarmProfileRepository(firestore: firestore);
    final a = session.capture()!;
    await repo.save(a, privateTestProfile('a'), online: true);
    expect((await repo.load(a))?.userId, 'a');
    expect(
      (await firestore.collection('farmers').doc('a').get()).data()?['userId'],
      'a',
    );
    auth.signIn(null);
    expect(OfflineStorage.getFarmProfile(session: session), isNull);
    expect(() => repo.cached(a), throwsA(isA<PrivateCacheSessionChanged>()));
    auth.signIn('b');
    expect(await repo.load(session.capture()!, online: false), isNull);
    await repo.save(session.capture()!, privateTestProfile('b'), online: true);
    expect(repo.cached(session.capture()!)?.userId, 'b');
    auth.signIn('a');
    expect(repo.cached(session.capture()!)?.farmerName, 'a private farm');
  });

  test('offline profile fallback and queued writes stay with their owner',
      () async {
    final repo = FarmProfileRepository(
      firestore: firestore,
      remoteLoader: (_) async => throw StateError('offline'),
    );
    await repo.save(session.capture()!, privateTestProfile('a'), online: false);
    expect((await repo.load(session.capture()!))?.userId, 'a');
    auth.signIn('b');
    expect(await repo.load(session.capture()!), isNull);
    expect(OfflineStorage.getSyncQueue().single['data']['userId'], 'a');
    await ConnectivityService()
        .syncPendingData(cacheSession: session, firestore: firestore);
    expect(
      (await firestore.collection('farmers').doc('a').get()).exists,
      isFalse,
    );
    expect(OfflineStorage.getSyncQueue(), hasLength(1));
    // Existing queues may have a timestamp which differs from their actual
    // Hive key. Remove the actual record after replay, including legacy items.
    final queue = Hive.box<String>('sync_queue');
    final originalKey = queue.keys.single;
    final queuedProfile = queue.get(originalKey)!;
    await queue.delete(originalKey);
    await queue.put('farm_profile_legacy_key', queuedProfile);
    auth.signIn('a');
    await ConnectivityService()
        .syncPendingData(cacheSession: session, firestore: firestore);
    expect(
      (await firestore.collection('farmers').doc('a').get()).data()?['userId'],
      'a',
    );
    expect(OfflineStorage.getSyncQueue(), isEmpty);
  });

  test('Hive restart and new session expose only the restored owner', () async {
    final repo = FarmProfileRepository(firestore: firestore);
    await repo.save(session.capture()!, privateTestProfile('a'), online: false);
    await Hive.close();
    session.dispose();
    auth.signIn('b');
    session = auth.session();
    await reopenPrivateCacheTestStorage(directory);
    expect(repo.cached(session.capture()!), isNull);
    auth.signIn('a');
    expect(repo.cached(session.capture()!)?.userId, 'a');
  });

  test('legacy farm profile migrates only for its explicit owner', () async {
    await OfflineStorage.save(
      OfflineStorage.farmProfileBox,
      'current',
      privateTestProfile('a').toJson(),
    );
    auth.signIn('b');
    final repo = FarmProfileRepository(firestore: firestore);
    expect(await repo.load(session.capture()!, online: false), isNull);
    auth.signIn('a');
    expect((await repo.load(session.capture()!, online: false))?.userId, 'a');
    expect(
      Hive.box<String>('farm_profile')
          .containsKey(OfflineStorage.farmProfileKey('a')),
      isTrue,
    );
    expect(Hive.box<String>('farm_profile').containsKey('current'), isTrue);
  });

  test('unowned legacy profile and mismatched scoped payload are rejected',
      () async {
    await OfflineStorage.save(
      'farm_profile',
      'current',
      {'farmerName': 'unknown private farmer'},
    );
    expect(OfflineStorage.getFarmProfile(session: session), isNull);
    await OfflineStorage.save(
      'farm_profile',
      OfflineStorage.farmProfileKey('a'),
      privateTestProfile('b').toJson(),
    );
    expect(OfflineStorage.getFarmProfile(session: session), isNull);
    await expectLater(
      OfflineStorage.saveFarmProfile(
        privateTestProfile('b').toJson(),
        lease: session.capture()!,
      ),
      throwsArgumentError,
    );
  });

  test('late Firestore profile cannot populate B or overwrite a new A session',
      () async {
    final pending = Completer<Map<String, dynamic>?>();
    final repo = FarmProfileRepository(remoteLoader: (_) => pending.future);
    final a = session.capture()!;
    final request = repo.load(a);
    auth
      ..signIn('b')
      ..signIn('a');
    await OfflineStorage.saveFarmProfile(
      privateTestProfile('a', 'fresh A').toJson(),
      lease: session.capture()!,
    );
    final assertion =
        expectLater(request, throwsA(isA<PrivateCacheSessionChanged>()));
    pending.complete(privateTestProfile('a', 'old A response').toJson());
    await assertion;
    expect(repo.cached(session.capture()!)?.farmerName, 'fresh A');
  });

  test('remote profile with foreign or absent UID is never cached', () async {
    await firestore
        .collection('farmers')
        .doc('a')
        .set(privateTestProfile('b').toJson());
    final repo = FarmProfileRepository(firestore: firestore);
    expect(await repo.load(session.capture()!), isNull);
    await firestore
        .collection('farmers')
        .doc('a')
        .set({'farmerName': 'unowned'});
    expect(await repo.load(session.capture()!), isNull);
    expect(repo.cached(session.capture()!), isNull);
  });

  test('disease history isolates A, signed out, B and A again', () async {
    final repo = DiseaseHistoryRepository();
    final a = session.capture()!;
    await repo.save(a, [privateTestDetection('a')]);
    auth.signIn(null);
    expect(session.capture(), isNull);
    await expectLater(repo.load(a), throwsA(isA<PrivateCacheSessionChanged>()));
    auth.signIn('b');
    expect(await repo.load(session.capture()!), isEmpty);
    await repo.save(session.capture()!, [privateTestDetection('b')]);
    expect((await repo.load(session.capture()!)).single.id, 'scan-b');
    auth.signIn('a');
    expect((await repo.load(session.capture()!)).single.id, 'scan-a');
  });

  test('new preferences instance after restart never adopts legacy history',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'detection_history',
      jsonEncode([privateTestDetection('unknown').toJson()]),
    );
    final repo = DiseaseHistoryRepository();
    expect(await repo.load(session.capture()!), isEmpty);
    await repo.save(session.capture()!, [privateTestDetection('a')]);
    session.dispose();
    SharedPreferences.resetStatic();
    auth.signIn('b');
    session = auth.session();
    expect(await DiseaseHistoryRepository().load(session.capture()!), isEmpty);
    auth.signIn('a');
    expect(
      (await DiseaseHistoryRepository().load(session.capture()!)).single.id,
      'scan-a',
    );
    expect(
      (await SharedPreferences.getInstance()).getString('detection_history'),
      contains('unknown private scan'),
    );
  });

  test('disease envelope rejects foreign owner and malformed history',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = DiseaseHistoryRepository();
    await prefs.setString(
      DiseaseHistoryRepository.keyFor('a'),
      jsonEncode({
        'version': 2,
        'ownerUid': 'b',
        'entries': [privateTestDetection('b').toJson()],
      }),
    );
    expect(await repo.load(session.capture()!), isEmpty);
    await prefs.setString(
      DiseaseHistoryRepository.keyFor('a'),
      '{invalid JSON',
    );
    expect(await repo.load(session.capture()!), isEmpty);
  });

  test('late preferences load/save are rejected after switch, even back to A',
      () async {
    final pending = Completer<SharedPreferences>();
    final repo = DiseaseHistoryRepository(preferences: () => pending.future);
    final a = session.capture()!;
    final read = repo.load(a);
    final write = repo.save(a, [privateTestDetection('old-a')]);
    auth
      ..signIn('b')
      ..signIn('a');
    final readAssertion =
        expectLater(read, throwsA(isA<PrivateCacheSessionChanged>()));
    final writeAssertion =
        expectLater(write, throwsA(isA<PrivateCacheSessionChanged>()));
    pending.complete(await SharedPreferences.getInstance());
    await Future.wait([readAssertion, writeAssertion]);
    expect(await DiseaseHistoryRepository().load(session.capture()!), isEmpty);
  });

  test('provider getter denies access before delayed auth notification',
      () async {
    final a = session.capture()!;
    await OfflineStorage.saveFarmProfile(
      privateTestProfile('a').toJson(),
      lease: a,
    );
    auth.uid = 'b';
    expect(a.isCurrent, isFalse);
    expect(session.capture(), isNull);
    expect(OfflineStorage.getFarmProfile(session: session), isNull);
    auth.changes.add('b');
    expect(session.capture()!.uid, 'b');
  });

  test('fresh unauthenticated session exposes no private Hive records',
      () async {
    await OfflineStorage.saveFarmProfile(
      privateTestProfile('a').toJson(),
      lease: session.capture()!,
    );
    await OfflineStorage.cacheDiseaseResult(
      'a-result',
      {'userId': 'a'},
      lease: session.capture()!,
    );
    session.dispose();
    auth.signIn(null);
    session = auth.session();
    expect(session.capture(), isNull);
    expect(OfflineStorage.getFarmProfile(session: session), isNull);
    expect(OfflineStorage.getAllDiseaseResults(session: session), isEmpty);
    auth.signIn('a');
    expect(OfflineStorage.getFarmProfile(session: session)?['userId'], 'a');
  });

  test('owner-only clears preserve another account and unrelated caches',
      () async {
    final history = DiseaseHistoryRepository();
    await OfflineStorage.saveFarmProfile(
      privateTestProfile('a').toJson(),
      lease: session.capture()!,
    );
    await history.save(session.capture()!, [privateTestDetection('a')]);
    await OfflineStorage.cacheDiseaseResult(
      'a-result',
      {'userId': 'a'},
      lease: session.capture()!,
    );
    await OfflineStorage.save(
      'weather_cache',
      'public-weather',
      {'temperature': 28},
    );
    auth.signIn('b');
    await OfflineStorage.saveFarmProfile(
      privateTestProfile('b').toJson(),
      lease: session.capture()!,
    );
    await history.save(session.capture()!, [privateTestDetection('b')]);
    await OfflineStorage.cacheDiseaseResult(
      'b-result',
      {'userId': 'b'},
      lease: session.capture()!,
    );
    await OfflineStorage.clearFarmProfile(session.capture()!);
    await OfflineStorage.clearDiseaseResults(session.capture()!);
    await history.clear(session.capture()!);
    expect(OfflineStorage.getFarmProfile(session: session), isNull);
    expect(OfflineStorage.getAllDiseaseResults(session: session), isEmpty);
    auth.signIn('a');
    expect(OfflineStorage.getFarmProfile(session: session)?['userId'], 'a');
    expect(
      OfflineStorage.getAllDiseaseResults(session: session).single['userId'],
      'a',
    );
    expect((await history.load(session.capture()!)).single.id, 'scan-a');
    expect(
      OfflineStorage.get('weather_cache', 'public-weather')?['temperature'],
      28,
    );
  });
}

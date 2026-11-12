import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/core/models/detection_history.dart';
import 'package:smart_gebere/core/models/farm_profile.dart';
import 'package:smart_gebere/core/services/private_cache_session.dart';

class TestCacheAuth {
  TestCacheAuth(this.uid);

  String? uid;
  final changes = StreamController<String?>.broadcast(sync: true);

  PrivateCacheSession session() => PrivateCacheSession(
        currentUserId: () => uid,
        authChanges: changes.stream,
      );

  void signIn(String? next) {
    uid = next;
    changes.add(next);
  }
}

Future<Directory> openPrivateCacheTestStorage() async {
  final directory =
      Directory.systemTemp.createTempSync('greenplan_cache_test_');
  Hive.init(directory.path);
  await reopenPrivateCacheTestStorage(directory);
  SharedPreferences.setMockInitialValues({});
  return directory;
}

Future<void> openInMemoryPrivateCacheTestStorage() async {
  for (final name in [
    'farm_profile',
    'disease_results',
    'sync_queue',
    'weather_cache',
  ]) {
    await Hive.openBox<String>(name, bytes: Uint8List(0));
  }
  SharedPreferences.setMockInitialValues({});
}

Future<void> reopenPrivateCacheTestStorage(Directory directory) async {
  Hive.init(directory.path);
  for (final name in [
    'farm_profile',
    'disease_results',
    'sync_queue',
    'weather_cache',
  ]) {
    await Hive.openBox<String>(name);
  }
}

Future<void> closePrivateCacheTestStorage(Directory directory) async {
  await Hive.close();
  // Only the fresh directory created by this fixture is removed.
  assert(directory.path.startsWith(Directory.systemTemp.path));
  assert(directory.path.contains('greenplan_cache_test_'));
  directory.deleteSync(recursive: true);
}

FarmProfile privateTestProfile(String uid, [String? name]) =>
    FarmProfile.fromJson({
      'id': 'farm-$uid',
      'userId': uid,
      'farmerName': name ?? '$uid private farm',
      'region': 'Oromia',
      'soilType': 'Unknown',
      'irrigationType': 'Rain-fed',
      'farmingExperience': '1-5 years',
      'farmingType': 'subsistence',
    });

DetectionEntry privateTestDetection(String uid) => DetectionEntry(
      id: 'scan-$uid',
      timestamp: DateTime(2026, 11, 8),
      result: '$uid private scan',
      diseaseName: '$uid private disease',
      confidence: 0.4,
      isHealthy: false,
    );

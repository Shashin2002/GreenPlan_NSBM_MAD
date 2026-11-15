import 'dart:async';
import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/Disease_page/disease_detection.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/core/services/disease_analysis_service.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/core/services/private_cache_session.dart';
import 'package:smart_gebere/features/ai_doctor/disease_history_repository.dart';
import 'package:smart_gebere/features/farm_profile/farm_profile_page.dart';
import 'package:smart_gebere/features/farm_profile/farm_profile_repository.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../../core/services/private_cache_test_support.dart';
import '../disease_detection/disease_detection_page_test.dart'
    show ImageFilePicker;

void main() {
  late TestCacheAuth auth;
  late PrivateCacheSession session;

  setUp(() async {
    await openInMemoryPrivateCacheTestStorage();
    auth = TestCacheAuth('a');
    session = auth.session();
  });
  tearDown(() async {
    session.dispose();
    await auth.changes.close();
    await Hive.close();
  });

  Widget host(Widget child) => ChangeNotifierProvider.value(
        value: ConnectivityService(),
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate],
          home: child,
        ),
      );

  void viewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  DiseaseAnalysisService service([
    Future<http.Response> Function()? response,
  ]) =>
      DiseaseAnalysisService(
        apiKey: 'test',
        preferredModel: 'test-model',
        isWeb: false,
        httpClient: MockClient(
          (_) => response == null
              ? Future.value(http.Response('{}', 200))
              : response(),
        ),
      );

  testWidgets('profile form clears at logout, isolates B and restores A',
      (tester) async {
    viewport(tester);
    final firestore = FakeFirebaseFirestore();
    await firestore
        .collection('farmers')
        .doc('a')
        .set(privateTestProfile('a').toJson());
    await firestore
        .collection('farmers')
        .doc('b')
        .set(privateTestProfile('b').toJson());
    await tester.pumpWidget(
      host(
        FarmProfilePage(
          cacheSession: session,
          repository: FarmProfileRepository(firestore: firestore),
          cropLibrary: const Stream<List<CropLibraryCrop>>.empty(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('a private farm'), findsOneWidget);
    auth.signIn(null);
    await tester.pumpAndSettle();
    expect(find.text('a private farm'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    auth.signIn('b');
    await tester.pumpAndSettle();
    expect(find.text('b private farm'), findsOneWidget);
    expect(find.text('a private farm'), findsNothing);
    auth.signIn('a');
    await tester.pumpAndSettle();
    expect(find.text('a private farm'), findsOneWidget);
    expect(find.text('b private farm'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('late profile response cannot refill a newly authenticated form',
      (tester) async {
    viewport(tester);
    final pendingA = Completer<Map<String, dynamic>?>();
    final repo = FarmProfileRepository(
      remoteLoader: (uid) => uid == 'a'
          ? pendingA.future
          : Future.value(privateTestProfile('b').toJson()),
    );
    await tester.pumpWidget(
      host(
        FarmProfilePage(
          cacheSession: session,
          repository: repo,
          cropLibrary: const Stream<List<CropLibraryCrop>>.empty(),
        ),
      ),
    );
    await tester.pump();
    auth.signIn('b');
    await tester.pumpAndSettle();
    expect(find.text('b private farm'), findsOneWidget);
    pendingA.complete(privateTestProfile('a', 'late A private farm').toJson());
    await tester.pumpAndSettle();
    expect(find.text('late A private farm'), findsNothing);
    expect(find.text('b private farm'), findsOneWidget);
    expect(OfflineStorage.getFarmProfile(session: session)?['userId'], 'b');
    expect(tester.takeException(), isNull);
  });

  testWidgets('pending image picker cannot populate B with A image',
      (tester) async {
    viewport(tester);
    final selection = Completer<void>();
    FilePicker.platform = ImageFilePicker(waitForSelection: selection);
    await tester.pumpWidget(
      host(
        ImageAnalyzer(
          cacheSession: session,
          analysisService: service(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppLocalizations(const Locale('en')).gallery));
    await tester.pump();
    auth.signIn('b');
    await tester.pumpAndSettle();
    selection.complete();
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    expect(await DiseaseHistoryRepository().load(session.capture()!), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('history detail sheet hides A on switch and A can reopen history',
      (tester) async {
    viewport(tester);
    // Resolve plugin initialization outside the widget test's fake clock.
    final preferences = await SharedPreferences.getInstance();
    final history =
        DiseaseHistoryRepository(preferences: () async => preferences);
    await history.save(session.capture()!, [privateTestDetection('a')]);
    await tester.pumpWidget(
      host(
        ImageAnalyzer(
          cacheSession: session,
          historyRepository: history,
          analysisService: service(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l = AppLocalizations(const Locale('en'));
    await tester.tap(find.text(l.detectionHistory));
    await tester.pumpAndSettle();
    await tester.tap(find.text('a private disease').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('a private scan'), findsWidgets);
    auth.signIn('b');
    await tester.pumpAndSettle();
    expect(find.textContaining('a private'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(await history.load(session.capture()!), isEmpty);
    // Auth listeners were registered in setUp's real async zone. Drain their
    // history read before advancing the widget test's fake clock.
    await tester.runAsync(() async {
      auth.signIn('a');
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pumpAndSettle();
    expect(
      (await history.load(session.capture()!))
          .map((entry) => entry.diseaseName),
      ['a private disease'],
    );
    await tester.tap(find.text(l.detectionHistory));
    await tester.pumpAndSettle();
    expect(find.text('a private disease'), findsOneWidget);
    auth.signIn(null);
    await tester.pumpAndSettle();
    expect(find.textContaining('a private'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'pending AI response cannot display, persist or callback after switch',
      (tester) async {
    viewport(tester);
    FilePicker.platform = ImageFilePicker();
    final pending = Completer<http.Response>();
    var requests = 0;
    var savedCallbacks = 0;
    await tester.pumpWidget(
      host(
        ImageAnalyzer(
          cacheSession: session,
          analysisService: service(() {
            requests++;
            return pending.future;
          }),
          onDetectionSaved: (_) => savedCallbacks++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l = AppLocalizations(const Locale('en'));
    await tester.tap(find.text(l.gallery));
    await tester.pumpAndSettle();
    final detect = find.widgetWithText(ElevatedButton, l.detect);
    await tester.ensureVisible(detect);
    await tester.tap(detect);
    await tester.pump();
    expect(requests, 1);
    auth.signIn('b');
    await tester.pumpAndSettle();
    pending.complete(
      http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': '**Disease Name:** A private delayed result'},
                ],
                'role': 'model',
              },
              'finishReason': 'STOP',
            }
          ],
        }),
        200,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('A private delayed result'), findsNothing);
    expect(savedCallbacks, 0);
    expect(await DiseaseHistoryRepository().load(session.capture()!), isEmpty);
    auth.signIn('a');
    expect(await DiseaseHistoryRepository().load(session.capture()!), isEmpty);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

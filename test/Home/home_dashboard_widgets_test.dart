import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/Home/created_task.dart';
import 'package:smart_gebere/Home/expected_event.dart';
import 'package:smart_gebere/Home/home_dashboard_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class _DashboardSource implements HomeDashboardDataSource {
  final List<String> createdRequests = [];
  final List<String> eventRequests = [];
  Future<List<Map<String, dynamic>>> Function(String userId) createdLoader =
      (_) async => [];
  Future<List<Map<String, dynamic>>> Function(String userId) eventLoader =
      (_) async => [];

  @override
  Future<List<Map<String, dynamic>>> loadCreatedCrops(String userId) {
    createdRequests.add(userId);
    return createdLoader(userId);
  }

  @override
  Future<List<Map<String, dynamic>>> loadExpectedEvents(String userId) {
    eventRequests.add(userId);
    return eventLoader(userId);
  }

  @override
  Future<void> updateTaskCompletion({
    required String userId,
    required int cropIndex,
    required int weekIndex,
    required List<int> completedTasks,
  }) async {}
}

Widget _host(Widget child) => MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SizedBox(height: 180, child: child),
      ),
    );

void main() {
  testWidgets('Expected Events uses the stable ongoing key with localized text',
      (tester) async {
    final source = _DashboardSource()
      ..eventLoader = (_) async => [
            {
              'name': 'Tomato',
              'stage': 'Growing',
              'isOngoing': true,
              'daysLeft': 3,
              'tasks': <String>[],
              'completedTasks': <int>{},
            },
          ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            height: 340,
            child:
                SlideableExpectedEvents(userId: 'user-a', dataSource: source),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(AppLocalizations(const Locale('en')).inProgress),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('Created Tasks reports loading errors and retries',
      (tester) async {
    final source = _DashboardSource();
    var attempts = 0;
    source.createdLoader = (_) async {
      attempts++;
      if (attempts == 1) throw StateError('offline');
      return [
        {
          'cropName': 'Test Tomato',
          'id': 'tomato-1',
          'weeks': <Map<String, dynamic>>[],
          'daysSinceFirstPlanting': 1,
          'progressPercentage': 5,
        },
      ];
    };

    await tester.pumpWidget(
      _host(
        SlideableCreatedTasks(userId: 'user-a', dataSource: source),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(AppLocalizations(const Locale('en')).dashboardLoadError),
      findsOneWidget,
    );
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Test Tomato'), findsOneWidget);
    expect(find.text('5%'), findsNothing);
    expect(source.createdRequests, ['user-a', 'user-a']);
  });

  testWidgets('Expected Events reports loading errors and retries to empty',
      (tester) async {
    final source = _DashboardSource();
    var attempts = 0;
    source.eventLoader = (_) async {
      attempts++;
      if (attempts == 1) throw StateError('offline');
      return [];
    };

    await tester.pumpWidget(
      _host(
        SlideableExpectedEvents(userId: 'user-a', dataSource: source),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(AppLocalizations(const Locale('en')).dashboardLoadError),
      findsOneWidget,
    );
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.event_available), findsOneWidget);
    expect(source.eventRequests, ['user-a', 'user-a']);
  });

  testWidgets('recreated dashboard sections load the new authenticated user',
      (tester) async {
    final source = _DashboardSource();
    final userA = Completer<List<Map<String, dynamic>>>();
    final userB = Completer<List<Map<String, dynamic>>>();
    source.createdLoader =
        (userId) => userId == 'user-a' ? userA.future : userB.future;

    await tester.pumpWidget(
      _host(
        SlideableCreatedTasks(
          key: const ValueKey('user-a'),
          userId: 'user-a',
          dataSource: source,
        ),
      ),
    );
    expect(source.createdRequests, ['user-a']);
    userA.complete([]);
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _host(
        SlideableCreatedTasks(
          key: const ValueKey('user-b'),
          userId: 'user-b',
          dataSource: source,
        ),
      ),
    );
    expect(source.createdRequests, ['user-a', 'user-b']);
    userB.complete([]);
    await tester.pumpAndSettle();
  });
}

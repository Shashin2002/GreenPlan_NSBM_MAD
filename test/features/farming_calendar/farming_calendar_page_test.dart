import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';
import 'package:smart_gebere/features/farming_calendar/farming_activity.dart';
import 'package:smart_gebere/features/farming_calendar/farming_calendar_gateway.dart';
import 'package:smart_gebere/features/farming_calendar/farming_calendar_page.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';

class TestCalendarGateway implements FarmingCalendarGateway {
  bool fail = false;
  final rows = <Map<String, dynamic>>[];
  final listeners = <StreamController<FarmingCalendarData>>{};
  FarmingCalendarData get data {
    final projected = projectFarmingCalendar(uid: 'a', reminders: rows);
    return FarmingCalendarData(
      activities: projected.activities,
      subjects: const [
        FarmingSubject('greenhouse:g1', 'Test greenhouse', cropName: 'Tomato'),
      ],
    );
  }

  void emit() {
    for (final listener in listeners) {
      listener.add(data);
    }
  }

  @override
  Stream<FarmingCalendarData> watch(String uid) {
    if (fail) return Stream.error(StateError('offline'));
    late StreamController<FarmingCalendarData> controller;
    controller = StreamController(
      onListen: () {
        listeners.add(controller);
        controller.add(data);
      },
      onCancel: () {
        listeners.remove(controller);
      },
    );
    return controller.stream;
  }

  @override
  Future<void> save(String uid, HarvestReminder activity) async {
    rows.removeWhere((row) => row['id'] == activity.id);
    rows.add({...activity.toMap(), 'id': activity.id});
    emit();
  }

  @override
  Future<void> setCompleted(
    String uid,
    FarmingActivity activity, {
    required bool completed,
  }) async {
    await save(
      uid,
      activity.reminder!
          .copyWith(activityStatus: completed ? 'completed' : 'scheduled'),
    );
  }
}

Widget calendarHost(
  TestCalendarGateway gateway, {
  Locale locale = const Locale('en'),
  double scale = 1,
  String? uid = 'a',
  ValueChanged<FarmingFilter>? onCategorySelected,
}) =>
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: FarmingCalendarPage(
          ownerUid: uid,
          displayName: 'Shashin',
          gateway: gateway,
          onCategorySelected: onCategorySelected,
          now: () => DateTime(2026, 11, 8, 8),
        ),
        bottomNavigationBar: GreenPlanBottomNavigationBar(
          currentIndex: 3,
          onDestinationSelected: (_) {},
        ),
      ),
    );
void main() {
  setUpAll(() async {
    for (final locale in ['en', 'si', 'ta']) {
      await initializeDateFormatting(locale);
    }
  });
  TestCalendarGateway populated() => TestCalendarGateway()
    ..rows.addAll([
      {
        'id': 'f1',
        'userId': 'a',
        'activityTitle': 'Apply Fertilizer',
        'activityCategory': 'fertilizer',
        'activityStatus': 'scheduled',
        'subjectId': 'greenhouse:g1',
        'cropType': 'Tomato',
        'plotName': 'Test greenhouse',
        'predictedDate': '2026-11-14T09:00:00',
        'remindAt': '2026-11-14T09:00:00',
        'enabled': false,
      },
      {
        'id': 'g1',
        'userId': 'a',
        'activityTitle': 'Check Plant Growth',
        'activityCategory': 'growth',
        'subjectId': 'greenhouse:g1',
        'predictedDate': '2026-11-09T11:00:00',
        'enabled': false,
      },
    ]);
  testWidgets('calendar categories dispatch to feature navigation',
      (tester) async {
    final opened = <FarmingFilter>[];
    await tester
        .pumpWidget(calendarHost(populated(), onCategorySelected: opened.add));
    await tester.pumpAndSettle();
    for (final filter in [
      FarmingFilter.harvest,
      FarmingFilter.growth,
      FarmingFilter.fertilizer,
    ]) {
      final chip = find.byKey(Key('calendar-filter-${filter.name}'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    expect(opened, [
      FarmingFilter.harvest,
      FarmingFilter.growth,
      FarmingFilter.fertilizer,
    ]);
  });
  testWidgets(
      'month navigation, selected date, markers and filters share real data',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(calendarHost(populated()));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byType(GreenPlanBottomNavigationBar), findsOneWidget);
    expect(
      find.byKey(const Key('calendar-marker-2026-11-14-fertilizer')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('calendar-previous-month')));
    await tester.pumpAndSettle();
    expect(find.text('October 2026'), findsOneWidget);
    await tester.tap(find.byKey(const Key('calendar-next-month')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-day-2026-11-14')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('calendar-activity-reminder:f1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('calendar-activity-reminder:g1')),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('calendar-filter-growth')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('calendar-marker-2026-11-14-fertilizer')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('calendar-activity-reminder:f1')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('category tiles keep the activity selector in sync',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(calendarHost(TestCalendarGateway()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-add-activity')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-category-tile-watering')));
    await tester.pumpAndSettle();
    final field = tester.state<FormFieldState<FarmingCategory>>(
      find.byKey(const Key('calendar-activity-type')),
    );
    expect(field.value, FarmingCategory.watering);
    await tester.tap(find.byKey(const Key('calendar-category-tile-harvest')));
    await tester.pumpAndSettle();
    expect(
      tester
          .state<FormFieldState<FarmingCategory>>(
            find.byKey(const Key('calendar-activity-type')),
          )
          .value,
      FarmingCategory.harvest,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Add Activity validates, saves once and appears on the selected day',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final gateway = TestCalendarGateway();
    await tester.pumpWidget(calendarHost(gateway));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-add-activity')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-activity-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-type-watering')));
    await tester.pumpAndSettle();
    final subject = find.byKey(const Key('calendar-activity-subject'));
    await tester.ensureVisible(subject);
    await tester.tap(subject);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test greenhouse').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('calendar-activity-title')),
      'Inspect seedlings',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('calendar-save-activity')));
    await tester.tap(find.byKey(const Key('calendar-save-activity')));
    await tester.pumpAndSettle();
    expect(gateway.rows, hasLength(1));
    expect(gateway.rows.single['activityCategory'], 'watering');
    final saved = find
        .byKey(Key('calendar-activity-reminder:${gateway.rows.single['id']}'));
    await tester.ensureVisible(saved);
    await tester.pumpAndSettle();
    expect(saved, findsOneWidget);
    await tester.tap(saved);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-complete-activity')));
    await tester.pumpAndSettle();
    expect(gateway.rows.single['activityStatus'], 'completed');
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'error state retries, empty state and signed-out isolation are visible',
      (tester) async {
    final gateway = TestCalendarGateway()..fail = true;
    await tester.pumpWidget(calendarHost(gateway));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('calendar-retry')), findsOneWidget);
    gateway.fail = false;
    await tester.tap(find.byKey(const Key('calendar-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('calendar-retry')), findsNothing);
    await tester.pumpWidget(calendarHost(gateway, uid: null));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('calendar-add-activity')), findsNothing);
    expect(find.text('Sign in to view your farming calendar.'), findsOneWidget);
  });
  for (final locale in const [Locale('en'), Locale('si', 'LK'), Locale('ta')]) {
    for (final width in [320.0, 1200.0]) {
      testWidgets(
          'calendar fits $width ${locale.languageCode} with accessible text',
          (tester) async {
        tester.view.physicalSize = Size(width, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester
            .pumpWidget(calendarHost(populated(), locale: locale, scale: 1.6));
        await tester.pumpAndSettle();
        expect(
          find.text(AppLocalizations(locale).text('fcTitle')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}

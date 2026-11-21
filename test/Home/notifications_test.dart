import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/notifications/notification_inbox.dart';
import 'package:smart_gebere/features/notifications/notifications_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

Map<String, dynamic> _crop(DateTime now) => {
      'crops': [
        {
          'id': 'tomato',
          'name': 'Tomato',
          'weeks': [
            {
              'date_range': [
                now.subtract(const Duration(days: 1)).toIso8601String(),
                now.add(const Duration(days: 1)).toIso8601String(),
              ],
              'tasks': ['Water', 'Feed'],
              'completedTasks': [0],
            },
            {
              'date_range': [
                now.add(const Duration(days: 5)).toIso8601String(),
                now.add(const Duration(days: 7)).toIso8601String(),
              ],
              'tasks': ['Future task'],
            },
          ],
        },
      ],
    };

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('only current, incomplete scheduled tasks become notices', () {
    final now = DateTime(2026, 11, 8, 12);
    final notices = noticesFromCrops(_crop(now), now);
    expect(notices, hasLength(1));
    expect(notices.single.detail, 'Tomato • Feed');
    expect(
      noticesFromCrops(
        {
          'crops': [
            null,
            {
              'weeks': ['invalid'],
            }
          ],
        },
        now,
      ),
      isEmpty,
    );
  });

  test('read state persists for the owner and never leaks to another account',
      () async {
    final firestore = FakeFirebaseFirestore();
    await firestore
        .collection('Farmers')
        .doc('owner')
        .set(_crop(DateTime.now()));
    await firestore
        .collection('Farmers')
        .doc('other')
        .set(_crop(DateTime.now()));
    final inbox = NotificationInbox();
    addTearDown(inbox.dispose);
    await inbox.connect('owner', firestore: firestore);
    await Future<void>.delayed(Duration.zero);
    expect(inbox.unreadCount, 1);
    await inbox.markRead(inbox.items);
    expect(inbox.unreadCount, 0);
    await inbox.connect('owner', firestore: firestore);
    await Future<void>.delayed(Duration.zero);
    expect(inbox.unreadCount, 0);
    await inbox.connect('other', firestore: firestore);
    await Future<void>.delayed(Duration.zero);
    expect(inbox.unreadCount, 1);
    await inbox.connect(null);
    expect(inbox.items, isEmpty);
  });

  for (final width in [320.0, 390.0, 768.0]) {
    testWidgets('notifications filter, navigate and mark read at $width',
        (tester) async {
      tester.view.physicalSize = Size(width, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final firestore = FakeFirebaseFirestore();
      final now = DateTime.now();
      await firestore.collection('Farmers').doc('owner').set(_crop(now));
      final inbox = NotificationInbox();
      try {
        await inbox.connect(
          'owner',
          firestore: firestore,
          reminders: Stream.value([
            HarvestReminder(
              id: 'harvest',
              userId: 'owner',
              harvestId: null,
              predictedDate: now,
              remindAt: now.subtract(const Duration(hours: 1)),
              leadTimeDays: 0,
              enabled: true,
              cropType: 'Cucumber',
              plotName: 'North plot',
            ),
          ]),
        );
        NoticeDestination? opened;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [AppLocalizations.delegate],
            home: NotificationsPage(
              inbox: inbox,
              displayName: 'Shashin',
              onOpen: (value) => opened = value,
              onDestination: (_) {},
              onMenu: () {},
              onProfile: () {},
              onRetry: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Notifications'), findsOneWidget);
        expect(inbox.unreadCount, 2);
        await tester
            .ensureVisible(find.byKey(const Key('notification-filter-2')));
        await tester.tap(find.byKey(const Key('notification-filter-2')));
        await tester.pumpAndSettle();
        expect(find.text('Crop care due'), findsNothing);
        expect(find.text('Harvest reminder'), findsOneWidget);
        await tester.tap(find.text('View harvest'));
        await tester.pumpAndSettle();
        expect(opened, NoticeDestination.harvest);
        expect(inbox.unreadCount, 1);
        await tester.tap(find.byKey(const Key('notifications-mark-all')));
        await tester.pumpAndSettle();
        expect(inbox.unreadCount, 0);
        await tester
            .ensureVisible(find.byKey(const Key('notification-filter-1')));
        await tester.tap(find.byKey(const Key('notification-filter-1')));
        await tester.pumpAndSettle();
        expect(find.text('No notifications here yet.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        inbox.dispose();
      }
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/unified_designer_dashboard.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  Widget buildDashboard({
    required VoidCallback onBack,
    required VoidCallback onProfile,
    required VoidCallback onNotifications,
    required VoidCallback onNewPlan,
    required ValueNotifier<int> unread,
  }) =>
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => UnifiedDesignerDashboard(
            onBack: onBack,
            onProfile: onProfile,
            onNotifications: onNotifications,
            notificationListenable: unread,
            unreadCount: () => unread.value,
            onNewPlan: onNewPlan,
            onMyPlans: () {},
            onTemplates: () {},
            onMeasurement: () {},
          ),
        ),
      );

  testWidgets('header actions delegate to the shared shell navigation',
      (tester) async {
    final unread = ValueNotifier(2);
    addTearDown(unread.dispose);
    var backPressed = false;
    var profileOpened = false;
    var notificationsOpened = false;
    var newPlanOpened = false;

    await tester.pumpWidget(
      buildDashboard(
        unread: unread,
        onBack: () => backPressed = true,
        onProfile: () => profileOpened = true,
        onNotifications: () => notificationsOpened = true,
        onNewPlan: () => newPlanOpened = true,
      ),
    );

    await tester.tap(find.byKey(const Key('designer-back-button')));
    await tester.tap(find.byKey(const Key('designer-profile-button')));
    await tester.tap(find.byKey(const Key('designer-notifications-button')));
    await tester.tap(find.text('New Greenhouse Plan'));

    expect(backPressed, isTrue);
    expect(profileOpened, isTrue);
    expect(notificationsOpened, isTrue);
    expect(newPlanOpened, isTrue);
    expect(find.text('2'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 390.0, 430.0, 768.0, 1024.0]) {
    testWidgets('header fits a $width pixel viewport', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final unread = ValueNotifier(0);
      addTearDown(unread.dispose);

      await tester.pumpWidget(
        buildDashboard(
          unread: unread,
          onBack: () {},
          onProfile: () {},
          onNotifications: () {},
          onNewPlan: () {},
        ),
      );

      expect(find.byKey(const Key('designer-back-button')), findsOneWidget);
      expect(find.byKey(const Key('designer-profile-button')), findsOneWidget);
      expect(
        find.byKey(const Key('designer-notifications-button')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

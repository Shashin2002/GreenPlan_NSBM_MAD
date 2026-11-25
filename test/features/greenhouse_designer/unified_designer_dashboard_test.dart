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
    VoidCallback? onGreenhouses,
    VoidCallback? onOpenSettings,
    VoidCallback? onLogout,
  }) =>
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => UnifiedDesignerDashboard(
            onBack: onBack,
            onProfile: onProfile,
            onGreenhouses: onGreenhouses,
            onOpenSettings: onOpenSettings,
            onLogout: onLogout,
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

  testWidgets('profile menu delegates to the shared shell navigation',
      (tester) async {
    final unread = ValueNotifier(2);
    addTearDown(unread.dispose);
    var backPressed = false;
    var profileOpened = false;
    var greenhousesOpened = false;
    var settingsOpened = false;
    var logoutRequested = false;
    var notificationsOpened = false;
    var newPlanOpened = false;

    await tester.pumpWidget(
      buildDashboard(
        unread: unread,
        onBack: () => backPressed = true,
        onProfile: () => profileOpened = true,
        onGreenhouses: () => greenhousesOpened = true,
        onOpenSettings: () => settingsOpened = true,
        onLogout: () => logoutRequested = true,
        onNotifications: () => notificationsOpened = true,
        onNewPlan: () => newPlanOpened = true,
      ),
    );

    await tester.tap(find.byKey(const Key('designer-back-button')));
    await tester.tap(find.byKey(const Key('designer-profile-button')));
    await tester.pumpAndSettle();

    expect(profileOpened, isFalse);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('My Greenhouses'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);

    await tester.tapAt(const Offset(8, 500));
    await tester.pumpAndSettle();
    expect(find.text('My Greenhouses'), findsNothing);

    await tester.tap(find.byKey(const Key('designer-profile-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(profileOpened, isTrue);

    await tester.tap(find.byKey(const Key('designer-profile-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Greenhouses'));
    await tester.pumpAndSettle();
    expect(greenhousesOpened, isTrue);

    await tester.tap(find.byKey(const Key('designer-profile-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(settingsOpened, isTrue);

    await tester.tap(find.byKey(const Key('designer-profile-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(logoutRequested, isTrue);

    await tester.tap(find.byKey(const Key('designer-notifications-button')));
    await tester.tap(find.text('New Greenhouse Plan'));

    expect(backPressed, isTrue);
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

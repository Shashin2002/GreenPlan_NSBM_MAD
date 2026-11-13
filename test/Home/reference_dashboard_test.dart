import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/Home/widgets/dashboard_stat_card.dart';
import 'package:smart_gebere/Home/widgets/home_feature_sections.dart';
import 'package:smart_gebere/Home/widgets/reference_dashboard.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  for (final width in [320.0, 360.0, 390.0, 430.0, 768.0, 1024.0, 1440.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('reference dashboard fits a $width pixel viewport at $scale',
          (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var weatherOpened = false;
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              body: ReferenceDashboard(
                displayName: 'Demo Grower',
                greeting: 'Good Afternoon',
                temperature: '29°C',
                condition: 'Thunderstorm',
                weatherData: null,
                onSettings: () {},
                onWeather: () => weatherOpened = true,
                onCrops: () {},
                statCards: [
                  DashboardStatCard(
                    key: const Key('active-crops-card'),
                    icon: Icons.grass,
                    label: AppLocalizations(const Locale('om')).activeCrops,
                    value: '4',
                    colors: const [Colors.green, Colors.green],
                  ),
                  DashboardStatCard(
                    key: const Key('total-tasks-card'),
                    icon: Icons.task_alt,
                    label: AppLocalizations(const Locale('om')).totalTasks,
                    value: '12',
                    colors: const [Colors.blue, Colors.blue],
                  ),
                ],
                actions: HomeQuickActions(
                  existingActions: [
                    HomeQuickAction(
                      label: 'Create Task',
                      icon: Icons.add_circle,
                      color: Colors.green,
                      onTap: () {},
                    ),
                  ],
                  onOpenFeature: (_) {},
                ),
                createdTasks: const SizedBox(height: 116),
                expectedEvents: const SizedBox(height: 90),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Demo Grower'), findsOneWidget);
        expect(
          tester.getSize(find.byKey(const Key('home-dashboard-surface'))).width,
          width < homeDashboardMaxWidth ? width : homeDashboardMaxWidth,
        );
        expect(find.text('Quick Actions'), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(find.text('Current Weather'), findsOneWidget);
        final activeCrops =
            tester.getRect(find.byKey(const Key('active-crops-card')));
        final totalTasks =
            tester.getRect(find.byKey(const Key('total-tasks-card')));
        final weather =
            tester.getRect(find.byKey(const Key('home-weather-card')));
        if (width >= 600) {
          expect(activeCrops.width, closeTo(weather.width, 0.01));
          expect(totalTasks.width, closeTo(weather.width, 0.01));
          expect(activeCrops.top, weather.top);
          expect(activeCrops.bottom, weather.bottom);
          expect(totalTasks.top, weather.top);
          expect(totalTasks.bottom, weather.bottom);
        } else {
          expect(activeCrops.width, closeTo(totalTasks.width, 0.01));
          expect(weather.width, greaterThan(activeCrops.width));
          expect(weather.top, greaterThan(activeCrops.bottom));
        }
        await tester.ensureVisible(find.text('Current Weather'));
        await tester.pump();
        await tester.tap(find.text('Current Weather').first);
        expect(weatherOpened, isTrue);
        expect(find.text('Track your crop progress'), findsOneWidget);
        expect(find.byType(AnimatedGreenhousePhoto), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

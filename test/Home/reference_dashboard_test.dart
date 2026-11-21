import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
            localizationsDelegates: const [AppLocalizations.delegate],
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
                actions: HomeQuickActions(
                  referenceLayout: true,
                  existingActions: homePrimaryActions(
                    l10n: AppLocalizations(const Locale('en')),
                    includeCreateTask: false,
                    onOpen: (_) {},
                  ),
                  onOpenFeature: (_) {},
                ),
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
        expect(find.text('Quick Actions'), findsNothing);
        expect(find.text('View All'), findsNothing);
        expect(find.text('Create Task'), findsNothing);
        expect(find.text('Designer'), findsNothing);
        expect(find.text('Created Tasks'), findsNothing);
        expect(find.text('Expected Events'), findsNothing);
        expect(find.text('Active Crops'), findsNothing);
        expect(find.text('Total Tasks'), findsNothing);
        expect(find.byKey(const Key('quick-action-inventory')), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(find.text('Current Weather'), findsOneWidget);
        await tester.ensureVisible(find.text('Current Weather'));
        await tester.pump();
        await tester.tap(find.text('Current Weather').first);
        expect(weatherOpened, isTrue);
        expect(find.text('Track your crop progress'), findsNothing);
        expect(find.byType(AnimatedGreenhousePhoto), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

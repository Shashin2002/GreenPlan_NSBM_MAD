import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/Home/widgets/animated_hero_section.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

Widget _host({
  required ValueChanged<BuildContext> onProfileTap,
  String? displayName = 'Sam Farmer',
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: CustomScrollView(
          slivers: [
            AnimatedHeroSection(
              weatherData: null,
              displayName: displayName,
              getGreeting: () => 'Good morning',
              getWeatherTemperature: () => '--',
              connectivity: ConnectivityService(),
              onProfileTap: () => onProfileTap(context),
              onNotificationsTap: () {},
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('avatar renders the initial and keeps its existing size',
      (tester) async {
    await tester.pumpWidget(
      _host(
        onProfileTap: (_) {},
      ),
    );

    expect(find.text('S'), findsOneWidget);
    expect(tester.getSize(find.byType(CircleAvatar)), const Size(56, 56));

    await tester.pumpWidget(
      _host(
        displayName: 'Amina Grower',
        onProfileTap: (_) {},
      ),
    );
    expect(find.text('A'), findsOneWidget);

    await tester.pumpWidget(
      _host(
        displayName: 'Farmer',
        onProfileTap: (_) {},
      ),
    );
    expect(find.text('F'), findsOneWidget);

    await tester.pumpWidget(
      _host(
        displayName: '',
        onProfileTap: (_) {},
      ),
    );
    expect(find.text('🌾'), findsOneWidget);
  });

  testWidgets('avatar opens a pushed Profile route and returns on Back',
      (tester) async {
    await tester.pumpWidget(
      _host(
        onProfileTap: (context) => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Profile page')),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('home-profile-avatar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Profile page'), findsOneWidget);

    Navigator.of(tester.element(find.text('Profile page'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('home-profile-avatar')), findsOneWidget);
  });

  testWidgets('avatar accessibility is localized and supports keyboard input',
      (tester) async {
    final semantics = tester.ensureSemantics();
    const localizedLabels = <(Locale, String)>[
      (Locale('en'), 'Open profile'),
      (Locale('si', 'LK'), 'පැතිකඩ විවෘත කරන්න'),
      (Locale('ta'), 'சுயவிவரத்தைத் திற'),
    ];

    try {
      for (final (locale, label) in localizedLabels) {
        await tester.pumpWidget(
          _host(
            locale: locale,
            onProfileTap: (_) {},
          ),
        );

        expect(find.byTooltip(label), findsOneWidget);
        final data = tester
            .getSemantics(find.byKey(const Key('home-profile-avatar')))
            .getSemanticsData();
        expect(data.label, label);
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
      }

      var activationCount = 0;
      await tester.pumpWidget(
        _host(
          onProfileTap: (_) => activationCount++,
        ),
      );
      final avatar = find.byKey(const Key('home-profile-avatar'));
      final inkWellFinder = find.descendant(
        of: avatar,
        matching: find.byType(InkWell),
      );
      final focusNode = tester.widget<InkWell>(inkWellFinder).focusNode;
      expect(focusNode, isNotNull);
      focusNode!.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(activationCount, 1);
      activationCount = 0;
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(activationCount, 1);

      final inkWell = tester.widget<InkWell>(inkWellFinder);
      expect(inkWell.mouseCursor, SystemMouseCursors.click);
      expect(inkWell.focusColor, isNot(Colors.transparent));
    } finally {
      semantics.dispose();
    }
  });
}

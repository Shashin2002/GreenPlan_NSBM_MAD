import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/ai_doctor/advisor_feature_routes.dart';
import 'package:smart_gebere/features/ai_doctor/ai_crop_doctor_page.dart';
import 'package:smart_gebere/features/ai_doctor/widgets/advisor_welcome.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';

Widget host(Widget page, {AppSettings? settings}) =>
    ChangeNotifierProvider.value(
      value: settings ?? AppSettings(),
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final width in [360.0, 941.0, 1440.0]) {
    testWidgets('advisor fits $width and language chips persist',
        (tester) async {
      tester.view.physicalSize = Size(width, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = AppSettings();
      await tester.pumpWidget(
        host(
          AICropDoctorPage(
            currentUserId: () => null,
            respond: (question, data, language) async => 'Advice',
          ),
          settings: settings,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('advisor-welcome')), findsOneWidget);
      expect(find.byKey(const Key('advisor-upload')), findsOneWidget);
      expect(find.text('Photo /\nUpload'), findsNothing);
      expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
      await tester.tap(find.byKey(const Key('advisor-language-si')));
      await tester.pumpAndSettle();
      expect(settings.aiLanguageCode, 'si');
      expect(
        (await SharedPreferences.getInstance())
            .getString('ai_response_language'),
        'si',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('history survives reopening and stays separate for each account',
      (tester) async {
    Widget page(String owner) => host(
          AICropDoctorPage(
            currentUserId: () => owner,
            loadAccountData: (_) async => {},
            respond: (_, __, ___) async => 'Saved crop advice',
          ),
        );
    await tester.pumpWidget(page('history-a'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('advisor-message-input')),
      'Explain drip irrigation',
    );
    await tester.tap(find.byKey(const Key('advisor-send')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(page('history-a'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chat history'));
    await tester.pumpAndSettle();
    expect(find.text('Explain drip irrigation'), findsOneWidget);
    await tester.tap(find.text('Explain drip irrigation'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved crop advice'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(page('history-b'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chat history'));
    await tester.pumpAndSettle();
    expect(find.text('No saved conversations yet'), findsOneWidget);
    expect(find.text('Explain drip irrigation'), findsNothing);
  });

  testWidgets('question sends fresh account context once and renders reply',
      (tester) async {
    var calls = 0;
    final answer = Completer<String>();
    await tester.pumpWidget(
      host(
        AICropDoctorPage(
          currentUserId: () => 'farmer-a',
          loadAccountData: (uid) async => {
            'owner': uid,
            'greenhouses': {'count': 2},
          },
          respond: (question, data, language) {
            calls++;
            expect(question, 'How many greenhouses do I have?');
            expect(data['owner'], 'farmer-a');
            expect(language, 'English');
            return answer.future;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('advisor-message-input')),
      'How many greenhouses do I have?',
    );
    await tester.tap(find.byKey(const Key('advisor-send')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('advisor-send')));
    await tester.pump();
    expect(calls, 1);
    answer.complete('You have two saved greenhouses.');
    await tester.pumpAndSettle();
    expect(find.textContaining('two saved greenhouses'), findsOneWidget);
    expect(find.byKey(const Key('advisor-welcome')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reply from previous account is discarded', (tester) async {
    var uid = 'account-a';
    final answer = Completer<String>();
    await tester.pumpWidget(
      host(
        AICropDoctorPage(
          currentUserId: () => uid,
          loadAccountData: (owner) async => {'owner': owner},
          respond: (question, data, language) => answer.future,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('advisor-message-input')),
      'Summarize my farm',
    );
    await tester.tap(find.byKey(const Key('advisor-send')));
    await tester.pump();
    uid = 'account-b';
    answer.complete('Private account A farm data');
    await tester.pumpAndSettle();
    expect(find.textContaining('Private account A'), findsNothing);
    expect(find.byKey(const Key('advisor-welcome')), findsOneWidget);
  });

  testWidgets('health category opens camera and gallery choices',
      (tester) async {
    await tester.pumpWidget(
      host(
        AICropDoctorPage(
          currentUserId: () => null,
          respond: (question, data, language) async => 'Advice',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester
        .ensureVisible(find.byKey(const Key('advisor-tool-cropHealth')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advisor-tool-cropHealth')));
    await tester.pumpAndSettle();
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });

  testWidgets('welcome prompts dispatch and dismissible notice works',
      (tester) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AdvisorWelcome(
              onTool: (_) {},
              onPrompt: (question) => selected = question,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advisor-dismiss-intro')));
    await tester.pump();
    expect(find.byKey(const Key('advisor-dismiss-intro')), findsNothing);
    final prompt = find.text('Is my tomato plant showing a disease?');
    await tester.ensureVisible(prompt);
    await tester.tap(prompt);
    expect(selected, 'Is my tomato plant showing a disease?');
  });

  test('farm tools have routes while photo action is handled inline', () {
    for (final tool in AdvisorTool.values) {
      expect(advisorToolLabel(tool), isNotEmpty);
      expect(
        advisorFeaturePage(tool, ownerUid: 'owner'),
        tool == AdvisorTool.cropHealth ? isNull : isA<Widget>(),
      );
    }
  });
}

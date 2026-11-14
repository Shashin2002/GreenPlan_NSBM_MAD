import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/signup/registration_readiness.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';
import 'package:smart_gebere/stream/stream_provider.dart';

void main() {
  Widget buildGate(
    Stream<UserModel?> stream, {
    RegistrationReadinessController? readiness,
  }) {
    return MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      home: AuthSessionGate(
        authState: stream,
        dashboardBuilder: (_) => const Text('dashboard'),
        signedOutBuilder: (_) => const Text('splash'),
        readinessController: readiness,
      ),
    );
  }

  testWidgets('shows a loading state before auth state is available',
      (tester) async {
    final controller = StreamController<UserModel?>();
    addTearDown(controller.close);
    await tester.pumpWidget(buildGate(controller.stream));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows splash for a signed-out session', (tester) async {
    await tester.pumpWidget(buildGate(Stream<UserModel?>.value(null)));
    await tester.pump();

    expect(find.text('splash'), findsOneWidget);
  });

  testWidgets('shows dashboard once for repeated authenticated updates',
      (tester) async {
    final controller = StreamController<UserModel?>();
    addTearDown(controller.close);
    await tester.pumpWidget(buildGate(controller.stream));

    controller.add(const UserModel(uid: 'farmer-1'));
    await tester.pump();
    controller.add(const UserModel(uid: 'farmer-1'));
    await tester.pump();

    expect(find.text('dashboard'), findsOneWidget);
    expect(find.text('splash'), findsNothing);
  });

  testWidgets('removes the protected dashboard after logout', (tester) async {
    final controller = StreamController<UserModel?>();
    addTearDown(controller.close);
    await tester.pumpWidget(buildGate(controller.stream));

    controller.add(const UserModel(uid: 'farmer-1'));
    await tester.pump();
    expect(find.text('dashboard'), findsOneWidget);

    controller.add(null);
    await tester.pump();
    expect(find.text('splash'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
  });

  testWidgets('holds a newly created user until profile setup completes',
      (tester) async {
    final readiness = RegistrationReadinessController()
      ..begin(email: 'farmer@example.com')
      ..attachUser('farmer-1');
    await tester.pumpWidget(
      buildGate(
        Stream<UserModel?>.value(
          const UserModel(uid: 'farmer-1', email: 'farmer@example.com'),
        ),
        readiness: readiness,
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);

    readiness.complete();
    await tester.pump();
    expect(find.text('dashboard'), findsOneWidget);
  });

  testWidgets('offers profile setup retry instead of opening dashboard',
      (tester) async {
    var retries = 0;
    final readiness = RegistrationReadinessController()
      ..begin(email: 'farmer@example.com')
      ..attachUser('farmer-1');
    Future<void> retryProfileSetup() async {
      retries++;
      readiness.complete();
    }

    readiness.fail(
      message: 'Profile setup failed.',
      retry: retryProfileSetup,
    );
    await tester.pumpWidget(
      buildGate(
        Stream<UserModel?>.value(
          const UserModel(uid: 'farmer-1', email: 'farmer@example.com'),
        ),
        readiness: readiness,
      ),
    );
    await tester.pump();

    expect(
      find.text(
        AppLocalizations(const Locale('en'))
            .text('registrationProfileIncomplete'),
      ),
      findsOneWidget,
    );
    expect(find.text('dashboard'), findsNothing);
    await tester.tap(
      find.text(AppLocalizations(const Locale('en')).text('retryProfileSetup')),
    );
    await tester.pump();

    expect(retries, 1);
    expect(find.text('dashboard'), findsOneWidget);
  });

  testWidgets('holds a new account while verification is pending',
      (tester) async {
    final readiness = RegistrationReadinessController()
      ..begin(email: 'farmer@example.com')
      ..attachUser('farmer-1')
      ..requireVerification();
    await tester.pumpWidget(
      buildGate(
        Stream<UserModel?>.value(
          const UserModel(uid: 'farmer-1', email: 'farmer@example.com'),
        ),
        readiness: readiness,
      ),
    );
    await tester.pump();

    expect(
      find.text('Finish account verification to continue.'),
      findsOneWidget,
    );
    expect(find.text('dashboard'), findsNothing);
  });
}

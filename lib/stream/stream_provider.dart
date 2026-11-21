import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/Home/home_screen.dart';
import 'package:smart_gebere/auth/signup/registration_readiness.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/splash/splash_screen.dart';

class UserModel {
  const UserModel({
    required this.uid,
    this.email,
    this.displayName,
  });

  final String uid;
  final String? email;
  final String? displayName;
}

class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  UserModel? _userFromFirebaseUser(User? user) {
    if (user == null) return null;

    return UserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  Stream<UserModel?> get user {
    return _auth.authStateChanges().map(_userFromFirebaseUser);
  }
}

class StreamProviderClass extends StatefulWidget {
  const StreamProviderClass({
    super.key,
    this.authState,
  });

  final Stream<UserModel?>? authState;

  @override
  State<StreamProviderClass> createState() => _StreamProviderClassState();
}

class _StreamProviderClassState extends State<StreamProviderClass> {
  Stream<UserModel?>? _productionAuthState;

  @override
  Widget build(BuildContext context) {
    final stream =
        widget.authState ?? (_productionAuthState ??= AuthService().user);

    return AuthSessionGate(authState: stream);
  }
}

class AuthSessionGate extends StatelessWidget {
  const AuthSessionGate({
    required this.authState,
    super.key,
    this.dashboardBuilder,
    this.signedOutBuilder,
    this.readinessController,
  });

  final Stream<UserModel?> authState;
  final WidgetBuilder? dashboardBuilder;
  final WidgetBuilder? signedOutBuilder;
  final RegistrationReadinessController? readinessController;

  @override
  Widget build(BuildContext context) {
    final readiness = readinessController ?? registrationReadiness;

    return AnimatedBuilder(
      animation: readiness,
      builder: (context, _) {
        return StreamBuilder<UserModel?>(
          stream: authState,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(context)
                              .message('uiUnableToCheckAuthenticationStatus'),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final user = snapshot.data;

            if (user == null) {
              return (signedOutBuilder ?? (_) => const SplashScreen())(context);
            }

            final normalizedEmail = user.email?.trim().toLowerCase();

            final isCreating =
                readiness.state == RegistrationReadiness.creating &&
                    normalizedEmail == readiness.email;

            final isInitializing =
                readiness.state == RegistrationReadiness.initializing &&
                    readiness.uid == user.uid;

            if (isCreating || isInitializing) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final registrationFailed =
                readiness.state == RegistrationReadiness.failed &&
                    readiness.uid == user.uid;

            if (registrationFailed) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppLocalizations.of(context).text(
                            'registrationProfileIncomplete',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: readiness.retry,
                          child: Text(
                            AppLocalizations.of(context).text(
                              'retryProfileSetup',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final verificationPending =
                readiness.state == RegistrationReadiness.verificationPending &&
                    readiness.uid == user.uid;

            if (verificationPending) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      AppLocalizations.of(context)
                          .message('uiFinishAccountVerificationToContinue'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }

            return (dashboardBuilder ?? (_) => const Home_Screen())(context);
          },
        );
      },
    );
  }
}

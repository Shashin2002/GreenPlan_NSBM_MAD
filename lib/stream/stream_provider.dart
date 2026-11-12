import 'package:smart_gebere/splash/splash_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/Home/Home.dart';
import 'package:smart_gebere/auth/signup/registration_readiness.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class UserModel {
  UserModel({required this.uid, this.email, this.displayName});
  final String uid;
  final String? email;
  final String? displayName;
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Convert Firebase User to UserModel
  UserModel? _userFromFirebaseUser(User? user) {
    return user != null
        ? UserModel(
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
          )
        : null;
  }

  // Auth Stream to listen for changes
  Stream<UserModel?> get user {
    return _auth.authStateChanges().map(_userFromFirebaseUser);
  }
}

class StreamProviderClass extends StatelessWidget {
  const StreamProviderClass({super.key, this.authState});

  /// Injectable for widget tests; production uses Firebase Auth's stream.
  final Stream<UserModel?>? authState;

  @override
  Widget build(BuildContext context) {
    final stream = authState ?? AuthService().user;
    return AuthSessionGate(authState: stream);
  }
}

/// Selects a stable root screen from Firebase Auth state without imperative
/// navigation, avoiding duplicate routes when the auth stream rebuilds.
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
    final readiness = readinessController ??
        // The singleton only protects the canonical Signup flow.
        registrationReadiness;
    return AnimatedBuilder(
      animation: readiness,
      builder: (context, _) => StreamBuilder<UserModel?>(
        stream: authState,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = snapshot.data;
          if (user != null &&
              ((readiness.state == RegistrationReadiness.creating &&
                      user.email?.trim().toLowerCase() == readiness.email) ||
                  (readiness.state == RegistrationReadiness.initializing &&
                      readiness.uid == user.uid))) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (user != null &&
              readiness.state == RegistrationReadiness.failed &&
              readiness.uid == user.uid) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppLocalizations.of(context)
                            .text('registrationProfileIncomplete'),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: readiness.retry,
                        child: Text(
                          AppLocalizations.of(context)
                              .text('retryProfileSetup'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          if (user != null &&
              readiness.state == RegistrationReadiness.verificationPending &&
              readiness.uid == user.uid) {
            return const Scaffold(
              body: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(AppLocalizations.of(context).inlineText('Finish account verification to continue.')),
                ),
              ),
            );
          }
          if (user != null) {
            return (dashboardBuilder ?? (_) => const Home_Screen())(context);
          }
          return (signedOutBuilder ?? (_) => const SplashScreen())(context);
        },
      ),
    );
  }
}

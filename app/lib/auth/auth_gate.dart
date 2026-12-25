import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../shell/app_shell.dart';
import '../state/app_state.dart';
import 'auth_service.dart';

/// The route guard: the app shell is only ever built for a signed-in user.
///
/// The surrounding MaterialApp is keyed by [AuthStatus], so any pushed route
/// (profile, sign-up) is discarded when the status changes.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.auth, required this.state});
  final AuthService auth;
  final AppState state;

  @override
  Widget build(BuildContext context) => switch (auth.status) {
    AuthStatus.signedIn => AppShell(state: state, auth: auth),
    AuthStatus.recovery => ResetPasswordScreen(auth: auth),
    AuthStatus.signedOut => LoginScreen(auth: auth),
  };
}

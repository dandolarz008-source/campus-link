import 'package:flutter/material.dart';

import 'auth/auth_gate.dart';
import 'auth/auth_service.dart';
import 'auth/supabase_auth_service.dart';
import 'config/env.dart';
import 'design/tokens.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AuthService auth = UnconfiguredAuthService();
  if (Env.isConfigured) {
    try {
      auth = await SupabaseAuthService.create();
    } catch (error) {
      // Stay locked on the login screen rather than crash on a blank page.
      debugPrint('Supabase start-up failed: ${error.runtimeType}');
    }
  }
  runApp(CampusLinkApp(auth: auth));
}

class CampusLinkApp extends StatefulWidget {
  const CampusLinkApp({super.key, required this.auth});
  final AuthService auth;
  @override
  State<CampusLinkApp> createState() => _CampusLinkAppState();
}

class _CampusLinkAppState extends State<CampusLinkApp> {
  final state = AppState();

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.auth,
    builder: (context, _) => MaterialApp(
      // A new key per status drops every route from the previous one.
      key: ValueKey(widget.auth.status),
      title: 'CampusLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: ClColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: ClColors.cyan,
          onPrimary: ClColors.bg,
          secondary: ClColors.purple,
          surface: ClColors.surface,
          onSurface: ClColors.text,
          onSurfaceVariant: ClColors.muted,
          error: ClColors.error,
        ),
      ),
      home: AuthGate(auth: widget.auth, state: state),
    ),
  );
}

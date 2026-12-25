import 'package:flutter/material.dart';

import 'design/tokens.dart';
import 'shell/app_shell.dart';
import 'state/app_state.dart';

void main() => runApp(const CampusLinkApp());

class CampusLinkApp extends StatefulWidget {
  const CampusLinkApp({super.key});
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
  Widget build(BuildContext context) => MaterialApp(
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
    home: AppShell(state: state),
  );
}

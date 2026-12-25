import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state, required this.auth});
  final AppState state;
  final AuthService auth;

  static const _pending = [
    ('Connection preferences', 'Server, reconnect, kill switch'),
    ('Notifications', 'Connection and data alerts'),
    ('Privacy', 'What we store, delete account'),
    ('Help', 'Diagnostics'),
    ('Subscription', 'Plans and payments'),
  ];

  @override
  Widget build(BuildContext context) => ClPage(
    title: 'Settings',
    children: [
      ClCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ProfileScreen(auth: auth)),
        ),
        child: ClRow(
          'Account',
          auth.account?.email ?? '',
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
      ClCard(
        onTap: () => state.setReduceMotion(!state.reduceMotion),
        child: ClRow(
          'Reduce motion',
          'Dark theme. Not saved after closing.',
          trailing: Switch(
            value: state.reduceMotion,
            onChanged: state.setReduceMotion,
          ),
        ),
      ),
      for (final (title, sub) in _pending)
        ClCard(
          onTap: () => notAvailable(context, '$title is not available yet.'),
          child: ClRow(title, '$sub · coming later'),
        ),
    ],
  );
}

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  static const _pending = [
    ('Connection preferences', 'Server, reconnect, kill switch'),
    ('Notifications', 'Connection and data alerts'),
    ('Privacy', 'What we store, delete account'),
    ('Help', 'Diagnostics'),
    ('Account', 'Sign in and subscription'),
  ];

  @override
  Widget build(BuildContext context) => ClPage(
    title: 'Settings',
    children: [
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

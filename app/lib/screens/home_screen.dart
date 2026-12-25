import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/connect_orb.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onChangeServer,
  });
  final AppState state;
  final VoidCallback onChangeServer;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 600 && size.height < 560;
    return ClPage(
      title: 'CampusLink',
      children: [
        ConnectOrb(
          size: compact
              ? 150
              : (size.width >= 1024 ? ClSize.orbDesktop : ClSize.orbMobile),
          onPressed: () => notAvailable(
            context,
            'VPN is not built yet. Your traffic is not protected.',
          ),
        ),
        ClCard(
          onTap: onChangeServer,
          child: ClRow(
            state.server.label,
            'Preferred location · planned, not available',
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
        if (!compact) ...const [
          Wrap(
            spacing: ClSpace.sm,
            runSpacing: ClSpace.sm,
            children: [_Stat('Ping'), _Stat('Download'), _Stat('Upload')],
          ),
          ClCard(
            child: ClRow(
              'Session data',
              'No session. Nothing is being measured.',
            ),
          ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 100),
    child: ClCard(
      child: Semantics(
        label: '$label: not measured',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: ClType.caption.copyWith(color: ClColors.muted)),
            const Text('—', style: ClType.title),
          ],
        ),
      ),
    ),
  );
}

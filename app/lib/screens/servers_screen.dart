import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../design/tokens.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class ServersScreen extends StatefulWidget {
  const ServersScreen({super.key, required this.state});
  final AppState state;
  @override
  State<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends State<ServersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final found = mockServers
        .where(
          (s) => s.label.toLowerCase().contains(_query.trim().toLowerCase()),
        )
        .toList();
    return ClPage(
      title: 'Servers',
      children: [
        TextField(
          decoration: const InputDecoration(
            labelText: 'Search locations',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        for (final s in found)
          ClCard(
            key: ValueKey(s.label),
            selected: s == widget.state.server,
            onTap: () => widget.state.selectServer(s),
            child: ClRow(
              s.label,
              'Planned, not available',
              trailing: Text(
                s == widget.state.server ? 'Preferred' : 'Choose',
                style: ClType.caption.copyWith(color: ClColors.cyan),
              ),
            ),
          ),
        if (found.isEmpty) const Text('No matching location.'),
      ],
    );
  }
}

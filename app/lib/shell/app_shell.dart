import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../design/tokens.dart';
import '../screens/home_screen.dart';
import '../screens/servers_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/usage_screen.dart';
import '../state/app_state.dart';
import '../widgets/node_logo.dart';

const _tabs = [
  ('Home', Icons.home_outlined),
  ('Servers', Icons.public),
  ('Usage', Icons.bar_chart),
  ('Settings', Icons.settings_outlined),
];

/// Bottom tabs under 600 dp, rail to 1023 dp, sidebar from 1024 dp.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.state, required this.auth});
  final AppState state;
  final AuthService auth;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final _bodyKey = GlobalKey();

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (context, _) {
      final media = MediaQuery.of(context);
      final still = media.disableAnimations || widget.state.reduceMotion;
      return MediaQuery(
        data: media.copyWith(disableAnimations: still),
        child: LayoutBuilder(
          builder: (context, box) => _layout(box.maxWidth, still),
        ),
      );
    },
  );

  Widget _layout(double width, bool still) {
    final pages = [
      HomeScreen(state: widget.state, onChangeServer: () => _go(1)),
      ServersScreen(state: widget.state),
      const UsageScreen(),
      SettingsScreen(state: widget.state, auth: widget.auth),
    ];
    // All pages stay alive so search text and scroll position survive.
    final body = Stack(
      key: _bodyKey,
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < pages.length; i++)
          IgnorePointer(
            ignoring: i != _index,
            child: ExcludeFocus(
              excluding: i != _index,
              child: ExcludeSemantics(
                excluding: i != _index,
                child: AnimatedOpacity(
                  opacity: i == _index ? 1 : 0,
                  duration: still ? Duration.zero : ClMotion.base,
                  curve: ClMotion.curve,
                  child: pages[i],
                ),
              ),
            ),
          ),
      ],
    );
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(.8, -1),
            radius: 1.3,
            colors: [Color(0xFF221A55), ClColors.bg],
          ),
        ),
        child: SafeArea(
          child: width < 600
              ? body
              : Row(
                  children: [
                    width < 1024 ? _rail() : _sidebar(),
                    Expanded(child: body),
                  ],
                ),
        ),
      ),
      bottomNavigationBar: width < 600
          ? NavigationBar(
              backgroundColor: ClColors.bg,
              selectedIndex: _index,
              onDestinationSelected: _go,
              destinations: [
                for (final t in _tabs)
                  NavigationDestination(icon: Icon(t.$2), label: t.$1),
              ],
            )
          : null,
    );
  }

  Widget _rail() => LayoutBuilder(
    builder: (_, box) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: IntrinsicHeight(
          child: NavigationRail(
            backgroundColor: Colors.transparent,
            labelType: NavigationRailLabelType.all,
            leading: const NodeLogo(),
            selectedIndex: _index,
            onDestinationSelected: _go,
            destinations: [
              for (final t in _tabs)
                NavigationRailDestination(icon: Icon(t.$2), label: Text(t.$1)),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _sidebar() => SizedBox(
    width: ClSize.sidebar,
    child: Material(
      color: ClColors.navy,
      child: ListView(
        padding: const EdgeInsets.all(ClSpace.md),
        children: [
          const ListTile(leading: NodeLogo(), title: Text('CampusLink')),
          for (var i = 0; i < _tabs.length; i++)
            ListTile(
              selected: i == _index,
              leading: Icon(_tabs[i].$2),
              title: Text(_tabs[i].$1),
              onTap: () => _go(i),
            ),
        ],
      ),
    ),
  );
}

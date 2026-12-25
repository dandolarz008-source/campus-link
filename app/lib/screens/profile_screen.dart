import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../widgets/common.dart';
import 'auth/auth_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.auth});
  final AuthService auth;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  late Future<void> _load = _fetch();

  Future<void> _fetch() async {
    _name.text = await widget.auth.loadDisplayName();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    try {
      await widget.auth.signOut();
    } on AuthFailure catch (e) {
      if (mounted) notAvailable(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Your profile',
    children: [
      ClCard(child: ClRow('Email', widget.auth.account?.email ?? '')),
      FutureBuilder<void>(
        future: _load,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ClCard(
              onTap: () => setState(() {
                _load = _fetch();
              }),
              child: ClRow('Profile not loaded', '${snapshot.error} Tap to retry.'),
            );
          }
          return AuthForm(
            action: 'Save name',
            fields: [
              AuthField(
                label: 'Display name',
                controller: _name,
                validator: (v) => (v ?? '').trim().length <= 60
                    ? null
                    : 'Use 60 characters or fewer',
              ),
            ],
            onSubmit: () async {
              await widget.auth.saveDisplayName(_name.text.trim());
              return 'Saved.';
            },
          );
        },
      ),
      OutlinedButton(onPressed: _signOut, child: const Text('Sign out')),
    ],
  );
}

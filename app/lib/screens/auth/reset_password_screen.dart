import 'package:flutter/material.dart';

import '../../auth/auth_service.dart';
import 'auth_widgets.dart';

/// Shown after a password recovery link; the app stays locked until done.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.auth});
  final AuthService auth;
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Choose a new password',
    children: [
      AuthForm(
        action: 'Save password',
        fields: [
          AuthField(
            label: 'New password',
            controller: _password,
            validator: validateNewPassword,
            obscure: true,
            autofill: AutofillHints.newPassword,
          ),
        ],
        onSubmit: () async {
          await widget.auth.updatePassword(_password.text);
          return null;
        },
      ),
      TextButton(
        onPressed: widget.auth.signOut,
        child: const Text('Cancel and sign out'),
      ),
    ],
  );
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../auth/auth_service.dart';
import 'auth_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, required this.auth});
  final AuthService auth;
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Create account',
    children: [
      AuthForm(
        action: 'Sign up',
        fields: [
          AuthField(
            label: 'Display name',
            controller: _name,
            validator: (v) {
              final length = (v ?? '').trim().length;
              return length >= 1 && length <= 60
                  ? null
                  : 'Enter 1 to 60 characters';
            },
            autofill: AutofillHints.name,
          ),
          AuthField(
            label: 'Email',
            controller: _email,
            validator: validateEmail,
            keyboard: TextInputType.emailAddress,
            autofill: AutofillHints.email,
          ),
          AuthField(
            label: 'Password',
            controller: _password,
            validator: validateNewPassword,
            obscure: true,
            autofill: AutofillHints.newPassword,
          ),
        ],
        onSubmit: () async {
          final confirm = await widget.auth.signUp(
            _name.text.trim(),
            _email.text.trim(),
            _password.text,
          );
          if (!confirm) return null;
          // Email links can only reopen the Android app at this stage.
          return defaultTargetPlatform == TargetPlatform.windows
              ? 'Check your email and confirm, then return here to log in.'
              : 'Check your email, then open the link on this device.';
        },
      ),
    ],
  );
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../auth/auth_service.dart';
import 'auth_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.auth});
  final AuthService auth;
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Reset password',
    children: [
      // Email links can only reopen the Android app at this stage.
      if (defaultTargetPlatform == TargetPlatform.windows)
        const Text('Password reset is only available in the Android app.')
      else
        AuthForm(
          action: 'Send reset link',
          fields: [
            AuthField(
              label: 'Email',
              controller: _email,
              validator: validateEmail,
              keyboard: TextInputType.emailAddress,
              autofill: AutofillHints.email,
            ),
          ],
          onSubmit: () async {
            await widget.auth.sendPasswordReset(_email.text.trim());
            // Same wording either way, so accounts cannot be probed.
            return 'If that account exists, a link is on its way. '
                'Open it on this device.';
          },
        ),
    ],
  );
}

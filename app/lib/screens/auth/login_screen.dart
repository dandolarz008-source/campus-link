import 'package:flutter/material.dart';

import '../../auth/auth_service.dart';
import '../../design/tokens.dart';
import 'auth_widgets.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});
  final AuthService auth;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _open(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final auth = widget.auth;
    final notice = auth.isConfigured
        ? auth.linkError
        : 'Sign-in is not configured in this build. See README.';
    return AuthScaffold(
      title: 'Log in to CampusLink',
      children: [
        if (notice != null)
          Text(notice, style: ClType.body.copyWith(color: ClColors.error)),
        AuthForm(
          action: 'Log in',
          fields: [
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
              validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
              obscure: true,
              autofill: AutofillHints.password,
            ),
          ],
          onSubmit: () async {
            await auth.signIn(_email.text.trim(), _password.text);
            return null;
          },
        ),
        TextButton(
          onPressed: () => _open(ForgotPasswordScreen(auth: auth)),
          child: const Text('Forgot password?'),
        ),
        TextButton(
          onPressed: () => _open(SignupScreen(auth: auth)),
          child: const Text('Create an account'),
        ),
      ],
    );
  }
}

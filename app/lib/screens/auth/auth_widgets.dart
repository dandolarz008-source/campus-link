import 'package:flutter/material.dart';

import '../../auth/auth_service.dart';
import '../../design/tokens.dart';
import '../../widgets/common.dart';
import '../../widgets/node_logo.dart';

/// Shared dark background and narrow column for account screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: Navigator.of(context).canPop()
        ? AppBar(backgroundColor: Colors.transparent)
        : null,
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(.8, -1),
          radius: 1.3,
          colors: [Color(0xFF221A55), ClColors.bg],
        ),
      ),
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ClPage(
              title: title,
              banner: null,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: NodeLogo(size: 56),
                ),
                ...children,
                Text(
                  'VPN is not built yet. Your traffic is not protected.',
                  style: ClType.caption.copyWith(color: ClColors.warning),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String? validateEmail(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
    ? null
    : 'Enter a valid email address';

String? validateNewPassword(String? v) =>
    (v ?? '').length >= 8 ? null : 'Use at least 8 characters';

/// Text field styled like the Servers search box.
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.obscure = false,
    this.keyboard,
    this.autofill,
  });
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool obscure;
  final TextInputType? keyboard;
  final String? autofill;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool visible = false;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    validator: widget.validator,
    obscureText: widget.obscure && !visible,
    enableSuggestions: !widget.obscure,
    autocorrect: false,
    keyboardType: widget.keyboard,
    autofillHints: widget.autofill == null ? null : [widget.autofill!],
    decoration: InputDecoration(
      labelText: widget.label,
      border: const OutlineInputBorder(),
      suffixIcon: widget.obscure
          ? IconButton(
              onPressed: () => setState(() => visible = !visible),
              icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
            )
          : null,
    ),
  );
}

/// A validated form with a submit button, busy state and result message.
class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.fields,
    required this.action,
    required this.onSubmit,
  });
  final List<Widget> fields;
  final String action;

  /// Returns an optional success message. Throws [AuthFailure] on error.
  final Future<String?> Function() onSubmit;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  bool _failed = false;
  String? _message;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    String? message;
    var failed = false;
    try {
      message = await widget.onSubmit();
    } on AuthFailure catch (e) {
      message = e.message;
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = failed;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final field in widget.fields) ...[
            field,
            const SizedBox(height: ClSpace.md),
          ],
          if (_message != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                _message!,
                style: ClType.body.copyWith(
                  color: _failed ? ClColors.error : ClColors.success,
                ),
              ),
            ),
            const SizedBox(height: ClSpace.md),
          ],
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(ClSize.touch),
            ),
            child: Text(_busy ? 'Please wait…' : widget.action),
          ),
        ],
      ),
    ),
  );
}

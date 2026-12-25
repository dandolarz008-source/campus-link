/// Build-time configuration, supplied with `--dart-define`.
///
/// Only the project URL and the *publishable* (anon) key belong in the app.
/// Never pass a `service_role` or `sb_secret_` key: anyone can read an APK.
library;

import 'dart:convert';

abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured =>
      supabaseUrl.startsWith('https://') &&
      supabaseKey.isNotEmpty &&
      !isSecretKey(supabaseKey);

  /// True for keys that bypass Row Level Security.
  static bool isSecretKey(String key) {
    if (key.startsWith('sb_secret_')) return true;
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      return payload.contains('"service_role"');
    } on FormatException {
      return false;
    }
  }
}

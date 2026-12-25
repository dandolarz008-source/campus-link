import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';
import 'auth_service.dart';
import 'secure_storage.dart';

/// Email links return to the app through this address. It must be listed in
/// Supabase > Authentication > URL Configuration > Redirect URLs.
const authRedirectUrl = 'com.example.campuslink://login-callback';

class SupabaseAuthService extends AuthService {
  SupabaseAuthService._(this._client) {
    _sync(_client.auth.currentSession);
    _subscription = _client.auth.onAuthStateChange.listen(
      _onAuthState,
      onError: _onAuthError,
    );
  }

  /// Initialises Supabase and restores any saved session.
  static Future<SupabaseAuthService> create() async {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        localStorage: SecureSessionStorage(),
        pkceAsyncStorage: SecurePkceStorage(),
      ),
    );
    return SupabaseAuthService._(Supabase.instance.client);
  }

  final SupabaseClient _client;
  late final StreamSubscription<AuthState> _subscription;
  AuthStatus _status = AuthStatus.signedOut;
  Account? _account;
  String? _linkError;

  @override
  AuthStatus get status => _status;
  @override
  Account? get account => _account;
  @override
  bool get isConfigured => true;
  @override
  String? get linkError => _linkError;

  void _sync(Session? session) {
    final user = session?.user;
    _account = user == null
        ? null
        : Account(id: user.id, email: user.email ?? '');
    if (user == null) {
      _status = AuthStatus.signedOut;
    } else if (_status != AuthStatus.recovery) {
      _status = AuthStatus.signedIn;
    }
  }

  void _onAuthState(AuthState data) {
    final before = _status;
    final beforeId = _account?.id;
    _sync(data.session);
    if (data.event == AuthChangeEvent.passwordRecovery && _account != null) {
      _status = AuthStatus.recovery;
    }
    if (_status != AuthStatus.signedOut) _linkError = null;
    if (_status != before || _account?.id != beforeId) notifyListeners();
  }

  void _onAuthError(Object error, StackTrace stack) {
    // Network failures during token refresh are retried by the library.
    if (error is AuthRetryableFetchException) return;
    _linkError =
        'That sign-in link did not work. It may have expired, or it was '
        'requested on another device. Request a new one.';
    notifyListeners();
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthRetryableFetchException {
      throw const AuthFailure('No connection. Check your internet and retry.');
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on PostgrestException {
      throw const AuthFailure('The server could not complete that request.');
    } catch (_) {
      throw const AuthFailure('Something went wrong. Check your connection.');
    }
  }

  @override
  Future<void> signIn(String email, String password) => _guard(() async {
    await _client.auth.signInWithPassword(email: email, password: password);
  });

  @override
  Future<bool> signUp(String name, String email, String password) =>
      _guard(() async {
        final response = await _client.auth.signUp(
          email: email,
          password: password,
          data: {'display_name': name},
          emailRedirectTo: authRedirectUrl,
        );
        return response.session == null;
      });

  @override
  Future<void> sendPasswordReset(String email) => _guard(
    () => _client.auth.resetPasswordForEmail(
      email,
      redirectTo: authRedirectUrl,
    ),
  );

  @override
  Future<void> updatePassword(String password) => _guard(() async {
    await _client.auth.updateUser(UserAttributes(password: password));
    _status = AuthStatus.signedIn;
    notifyListeners();
  });

  @override
  Future<void> signOut() => _guard(() => _client.auth.signOut());

  @override
  Future<String> loadDisplayName() => _guard(() async {
    final row = await _client
        .from('profiles')
        .select('display_name')
        .eq('id', _account!.id)
        .single();
    return row['display_name'] as String? ?? '';
  });

  @override
  Future<void> saveDisplayName(String name) => _guard(() async {
    await _client
        .from('profiles')
        .update({'display_name': name})
        .eq('id', _account!.id)
        .select('id')
        .single();
  });

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

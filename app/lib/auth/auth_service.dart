import 'package:flutter/foundation.dart';

/// Where the user is in the sign-in flow. Route guards depend only on this.
enum AuthStatus { signedOut, signedIn, recovery }

/// The signed-in person, independent of any backend library.
class Account {
  const Account({required this.id, required this.email});
  final String id, email;
}

/// An error whose [message] is safe to show to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Contract used by the UI. Tests provide a fake implementation.
abstract class AuthService extends ChangeNotifier {
  AuthStatus get status;
  Account? get account;

  /// False when the build has no Supabase settings.
  bool get isConfigured;

  /// Problem from an email link (expired, wrong device), or null.
  String? get linkError;

  Future<void> signIn(String email, String password);

  /// Returns true when the user must confirm their email before signing in.
  Future<bool> signUp(String name, String email, String password);

  Future<void> sendPasswordReset(String email);
  Future<void> updatePassword(String password);
  Future<void> signOut();

  Future<String> loadDisplayName();
  Future<void> saveDisplayName(String name);
}

/// Used when Supabase settings are missing. Nobody can get past the guard.
class UnconfiguredAuthService extends AuthService {
  static const _failure = AuthFailure(
    'Sign-in is not configured in this build.',
  );

  @override
  AuthStatus get status => AuthStatus.signedOut;
  @override
  Account? get account => null;
  @override
  bool get isConfigured => false;
  @override
  String? get linkError => null;
  @override
  Future<void> signIn(String email, String password) async => throw _failure;
  @override
  Future<bool> signUp(String name, String email, String password) async =>
      throw _failure;
  @override
  Future<void> sendPasswordReset(String email) async => throw _failure;
  @override
  Future<void> updatePassword(String password) async => throw _failure;
  @override
  Future<void> signOut() async {}
  @override
  Future<String> loadDisplayName() async => throw _failure;
  @override
  Future<void> saveDisplayName(String name) async => throw _failure;
}

import 'package:campuslink/auth/auth_service.dart';
import 'package:campuslink/config/env.dart';
import 'package:campuslink/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuth extends AuthService {
  FakeAuth([this._status = AuthStatus.signedIn]);
  AuthStatus _status;

  void setStatus(AuthStatus value) {
    _status = value;
    notifyListeners();
  }

  @override
  AuthStatus get status => _status;
  @override
  Account? get account => _status == AuthStatus.signedOut
      ? null
      : const Account(id: 'test', email: 'test@example.com');
  @override
  bool get isConfigured => true;
  @override
  String? get linkError => null;
  @override
  Future<void> signIn(String email, String password) async =>
      throw const AuthFailure('Invalid login credentials');
  @override
  Future<bool> signUp(String name, String email, String password) async => true;
  @override
  Future<void> sendPasswordReset(String email) async {}
  @override
  Future<void> updatePassword(String password) async =>
      setStatus(AuthStatus.signedIn);
  @override
  Future<void> signOut() async => setStatus(AuthStatus.signedOut);
  @override
  Future<String> loadDisplayName() async => 'Test User';
  @override
  Future<void> saveDisplayName(String name) async {}
}

void main() {
  Future<void> open(
    WidgetTester tester,
    Size size, [
    AuthService? auth,
  ]) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(CampusLinkApp(auth: auth ?? FakeAuth()));
    await tester.pumpAndSettle();
  }

  testWidgets('connect never claims a connection', (tester) async {
    await open(tester, const Size(390, 844));
    await tester.tap(find.text('Tap to connect'));
    await tester.pumpAndSettle();
    expect(find.text('Not connected'), findsOneWidget);
    expect(find.textContaining('not protected'), findsOneWidget);
  });

  for (final (size, nav) in [
    (const Size(360, 640), NavigationBar),
    (const Size(800, 600), NavigationRail),
    (const Size(1280, 720), ListTile),
  ]) {
    testWidgets('layout at ${size.width}', (tester) async {
      await open(tester, size);
      expect(find.byType(nav), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('guard hides the app when signed out', (tester) async {
    await open(tester, const Size(390, 844), FakeAuth(AuthStatus.signedOut));
    expect(find.text('Log in to CampusLink'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('login shows validation and server errors', (tester) async {
    await open(tester, const Size(390, 844), FakeAuth(AuthStatus.signedOut));
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'a@b.co');
    await tester.enterText(find.byType(TextFormField).last, 'password1');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid login credentials'), findsOneWidget);
  });

  testWidgets('signing out closes pushed screens', (tester) async {
    final auth = FakeAuth();
    await open(tester, const Size(390, 844), auth);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);
    auth.setStatus(AuthStatus.signedOut);
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsNothing);
    expect(find.text('Log in to CampusLink'), findsOneWidget);
  });

  testWidgets('recovery link locks the app until reset', (tester) async {
    await open(tester, const Size(390, 844), FakeAuth(AuthStatus.recovery));
    expect(find.text('Choose a new password'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  test('secret keys are rejected', () {
    expect(Env.isSecretKey('sb_secret_abc'), isTrue);
    expect(Env.isSecretKey('sb_publishable_abc'), isFalse);
  });
}

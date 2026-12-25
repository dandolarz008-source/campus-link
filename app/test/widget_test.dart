import 'package:campuslink/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CampusLinkApp());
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
}

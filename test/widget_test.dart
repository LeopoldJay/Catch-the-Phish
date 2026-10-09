import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/app.dart';
import 'package:catch_the_phish/screens/dsi_screen.dart';
import 'package:catch_the_phish/screens/user_screen.dart';

void main() {
  testWidgets("l'accueil propose les deux rôles", (tester) async {
    await tester.pumpWidget(const CatchThePhishApp());

    expect(find.text('Catch the Phish'), findsOneWidget);
    expect(find.text('Utilisateur'), findsOneWidget);
    expect(find.text('DSI'), findsOneWidget);
  });

  testWidgets("le rôle Utilisateur ouvre son écran", (tester) async {
    await tester.pumpWidget(const CatchThePhishApp());

    await tester.ensureVisible(find.text('Utilisateur'));
    await tester.tap(find.text('Utilisateur'));
    await tester.pumpAndSettle();

    expect(find.byType(UserScreen), findsOneWidget);
  });

  testWidgets("le rôle DSI ouvre son écran", (tester) async {
    await tester.pumpWidget(const CatchThePhishApp());

    await tester.ensureVisible(find.text('DSI'));
    await tester.tap(find.text('DSI'));
    await tester.pumpAndSettle();

    expect(find.byType(DsiScreen), findsOneWidget);
  });

  testWidgets("l'accueil tient sur un petit écran avec un texte agrandi", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const CatchThePhishApp());

    expect(tester.takeException(), isNull);
  });
}

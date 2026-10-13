import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/dsi/dsi_app_screen.dart';
import 'package:catch_the_phish/dsi/dsi_home_screen.dart';
import 'package:catch_the_phish/dsi/dsi_scenario.dart';
import 'package:catch_the_phish/dsi/dsi_scenario_repository.dart';
import 'package:catch_the_phish/screens/dsi_screen.dart';

class FakeRepository implements DsiScenarioRepository {
  const FakeRepository(this.scenarios);

  final List<DsiScenario> scenarios;

  @override
  String get sourceLabel => 'test';

  @override
  Future<List<DsiScenario>> loadAll() async => scenarios;
}

const tutorial = DsiScenario(
  id: 'tutoriel',
  version: 1,
  title: 'Journée 0 — Tutoriel',
  entries: [
    ReferentialEntry(
      id: 'D1',
      tab: ReferentialTab.domains,
      title: 'nordaxis.example',
      text: "Messagerie de l'entreprise.",
    ),
    ReferentialEntry(
      id: 'A1',
      tab: ReferentialTab.contacts,
      title: 'Claire Martin',
      detail: 'c.martin@nordaxis.example · poste 1204',
      text: 'Ressources humaines',
    ),
  ],
);

const dayOne = DsiScenario(
  id: 'journee-1',
  version: 2,
  title: 'Journée 1',
  timeLimit: Duration(minutes: 5),
  entries: [
    ReferentialEntry(
      id: 'P1',
      tab: ReferentialTab.procedures,
      title: 'Mots de passe',
      text: 'La DSI ne demande jamais de mot de passe.',
    ),
    ReferentialEntry(
      id: 'P5',
      tab: ReferentialTab.procedures,
      title: 'Changement de RIB',
      text: 'À confirmer par téléphone.',
      isNew: true,
    ),
  ],
);

Future<void> openPost(
  WidgetTester tester, {
  List<DsiScenario> scenarios = const [tutorial, dayOne],
}) async {
  await tester.pumpWidget(
    MaterialApp(home: DsiScreen(repository: FakeRepository(scenarios))),
  );
  await tester.tap(find.text('Continuer'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("l'introduction rappelle le rôle sans parler de A ni de B", (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: DsiScreen(repository: FakeRepository([]))),
    );

    expect(find.text('VOTRE RÔLE : DSI'), findsOneWidget);
    expect(find.textContaining('analyste'), findsNothing);
    expect(find.textContaining('Agent'), findsNothing);
  });

  testWidgets('le poste propose de charger une journée, puis le top départ', (
    tester,
  ) async {
    await openPost(tester);

    expect(find.text('Référentiel du jour'), findsOneWidget);
    expect(find.text('Journée 0 — Tutoriel'), findsOneWidget);
    expect(find.text('5 min · 1 nouveauté'), findsOneWidget);

    await tester.tap(find.text('Charger'));
    await tester.pumpAndSettle();

    expect(find.text('Journée chargée'), findsOneWidget);
    expect(find.text('tutoriel · v1'), findsOneWidget);
    expect(find.text('Source : test'), findsOneWidget);

    await tester.tap(find.text('Top départ'));
    await tester.pumpAndSettle();

    expect(find.text('Journée sans timer'), findsOneWidget);
    expect(find.text('--:--'), findsOneWidget);
    // Le code ne s'affiche qu'au chargement, plus sous le timer.
    expect(find.text('tutoriel · v1'), findsNothing);
  });

  testWidgets("sans journée chargée, les applications restent fermées", (
    tester,
  ) async {
    await openPost(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Annuaire'));
    await tester.pumpAndSettle();

    expect(find.text("Chargez d'abord la journée"), findsOneWidget);
    expect(find.byType(DsiAppScreen), findsNothing);
  });

  testWidgets('une rubrique liste ses entrées et revient au poste', (
    tester,
  ) async {
    await openPost(tester);
    await tester.tap(find.text('Charger'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Top départ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Annuaire'));
    await tester.pumpAndSettle();

    expect(find.text('CONTACTS · 1'), findsOneWidget);
    expect(find.text('Claire Martin'), findsOneWidget);
    expect(find.text('c.martin@nordaxis.example · poste 1204'), findsOneWidget);
    expect(find.text('nordaxis.example'), findsNothing);

    await tester.tap(find.byTooltip('Retour au poste'));
    await tester.pumpAndSettle();

    expect(find.byType(DsiHomeScreen), findsOneWidget);
    expect(find.byType(DsiAppScreen), findsNothing);
  });

  testWidgets('une journée chronométrée affiche timer et nouveautés', (
    tester,
  ) async {
    await openPost(tester);
    expect(find.text('Timer allongé (×2)'), findsNothing);
    await tester.tap(find.text('Journée 1'));
    await tester.pump();

    await tester.tap(find.text('Charger'));
    await tester.pumpAndSettle();
    expect(find.text('journee-1 · v2'), findsOneWidget);
    await tester.tap(find.text('Top départ'));
    await tester.pumpAndSettle();

    expect(find.text('05:00'), findsOneWidget);
    expect(find.bySemanticsLabel('Nouveautés du jour, 1'), findsOneWidget);

    // Le timer lit l'heure réelle : on laisse passer une vraie seconde.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1100)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('04:59'), findsOneWidget);

    await tester.tap(find.text('Procédures'));
    await tester.pumpAndSettle();
    expect(find.text('NOUVEAU'), findsOneWidget);
    expect(find.text('INDICATIF'), findsOneWidget);
  });

  testWidgets('le menu permet de quitter le rôle', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const DsiScreen(repository: FakeRepository([tutorial])),
              ),
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitter le rôle DSI'));
    await tester.pumpAndSettle();

    // Annuler la confirmation laisse sur le poste.
    expect(find.text('Quitter le rôle DSI ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.byType(DsiHomeScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitter le rôle DSI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitter'));
    await tester.pumpAndSettle();

    expect(find.text('Ouvrir'), findsOneWidget);
    expect(find.byType(DsiHomeScreen), findsNothing);
  });

  testWidgets('le retour système demande aussi confirmation', (tester) async {
    await openPost(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Quitter le rôle DSI ?'), findsOneWidget);
    expect(find.byType(DsiHomeScreen), findsOneWidget);
  });

  testWidgets('changer de journée demande confirmation', (tester) async {
    await openPost(tester);
    await tester.tap(find.text('Charger'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Top départ'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Changer de journée'));
    await tester.pumpAndSettle();

    expect(find.text('Changer de journée ?'), findsOneWidget);
    expect(find.text('Référentiel du jour'), findsNothing);

    await tester.tap(find.text('Changer'));
    await tester.pumpAndSettle();
    expect(find.text('Référentiel du jour'), findsOneWidget);
  });

  testWidgets('le poste ne propose ni recherche ni icône Journée', (
    tester,
  ) async {
    await openPost(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.text('Recherche'), findsNothing);
    expect(find.text('Journée'), findsNothing);
    expect(find.text('Menu'), findsOneWidget);
  });

  testWidgets('le poste tient sur un petit écran avec un texte agrandi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await openPost(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Charger'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Top départ'));
    await tester.tap(find.text('Top départ'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Annuaire'));
    await tester.tap(find.text('Annuaire'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

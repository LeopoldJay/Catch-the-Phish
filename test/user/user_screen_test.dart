import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catch_the_phish/app.dart';
import 'package:catch_the_phish/screens/user_screen.dart';
import 'package:catch_the_phish/user/inbox_screen.dart';
import 'package:catch_the_phish/user/mail_theme.dart';
import 'package:catch_the_phish/user/mail_widgets.dart';
import 'package:catch_the_phish/user/result_outbox.dart';
import 'package:catch_the_phish/user/summary_screen.dart';
import 'package:catch_the_phish/user/user_scenario.dart';
import 'package:catch_the_phish/user/user_scenario_repository.dart';

import 'helpers.dart';

final _emails = tutorial.emails;

/// Compte les écrans ouverts.
class _PushCounter extends NavigatorObserver {
  var count = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => count++;
}

/// Le point bleu « non lu » sur la ligne de [sender] dans la boîte.
Finder _unreadDot(String sender) => find.descendant(
  of: find.ancestor(of: find.text(sender), matching: find.byType(InkWell)),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.decoration ==
            const BoxDecoration(color: MailColors.blue, shape: BoxShape.circle),
  ),
);

/// Touche un bouton, quitte à faire défiler l'écran pour l'atteindre.
Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// « Terminer la journée », confirmé s'il reste des emails non traités.
Future<void> _endDay(WidgetTester tester) async {
  await _tap(tester, 'Terminer la journée');
  if (find.text('Terminer la journée ?').evaluate().isNotEmpty) {
    await _tap(tester, 'Terminer');
  }
}

/// L'écran du pseudo, avec le tutoriel comme seule journée et un faux envoi
/// des résultats.
Future<void> _openUserScreen(WidgetTester tester, {FakeSender? sender}) =>
    tester.pumpWidget(
      MaterialApp(
        home: UserScreen(
          repository: FakeRepository([tutorial]),
          outbox: ResultOutbox(sender: sender ?? FakeSender()),
        ),
      ),
    );

/// Du pseudo jusqu'au top départ du tutoriel.
Future<void> _startTutorial(
  WidgetTester tester, {
  String? pseudo,
  FakeSender? sender,
}) async {
  await _openUserScreen(tester, sender: sender);
  if (pseudo == null) {
    await _tap(tester, 'Jouer sans envoyer mes résultats');
  } else {
    await tester.enterText(find.byType(TextField), pseudo);
    await _tap(tester, "J'accepte et je continue");
  }
  await _tap(tester, tutorial.title);
  await _tap(tester, 'Top départ');
}

Future<void> _openInbox(WidgetTester tester) =>
    tester.pumpWidget(MaterialApp(home: InboxScreen(scenario: tutorial)));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('un pseudo fait 2 à 20 lettres, chiffres, « - » ou « _ »', () {
    for (final pseudo in ['renard42', 'Élodie', 'jean-luc_2']) {
      expect(isValidPseudo(pseudo), isTrue, reason: pseudo);
    }
    for (final pseudo in [
      '',
      'a',
      'Jean Dupont',
      ' renard42',
      'renard42 ',
      'x' * 21,
      'renard!',
    ]) {
      expect(isValidPseudo(pseudo), isFalse, reason: pseudo);
    }
  });

  testWidgets('le pseudo est vérifié avant de jouer', (tester) async {
    await _openUserScreen(tester);
    await tester.enterText(find.byType(TextField), 'Jean Dupont');
    await _tap(tester, "J'accepte et je continue");

    expect(
      find.text('2 à 20 caractères : lettres, chiffres, « - » ou « _ ».'),
      findsOneWidget,
    );
    expect(find.text('Journée'), findsNothing);

    await tester.enterText(find.byType(TextField), 'renard42');
    await _tap(tester, "J'accepte et je continue");
    await _tap(tester, tutorial.title);

    expect(find.text('Pseudo : renard42'), findsOneWidget);

    await _tap(tester, 'Top départ');

    final inbox = tester.widget<InboxScreen>(find.byType(InboxScreen));
    expect(inbox.pseudo, 'renard42');
  });

  testWidgets('on peut jouer sans envoyer ses résultats', (tester) async {
    await _openUserScreen(tester);
    await _tap(tester, 'Jouer sans envoyer mes résultats');
    await _tap(tester, tutorial.title);

    expect(find.text('Partie sans envoi des résultats'), findsOneWidget);

    await _tap(tester, 'Top départ');

    final inbox = tester.widget<InboxScreen>(find.byType(InboxScreen));
    expect(inbox.pseudo, isNull);
  });

  testWidgets('la journée chargée montre le code à comparer avec la DSI', (
    tester,
  ) async {
    await _openUserScreen(tester);
    await _tap(tester, 'Jouer sans envoyer mes résultats');

    expect(find.text('J0'), findsOneWidget);
    expect(find.text('5 emails · sans timer'), findsOneWidget);

    await _tap(tester, tutorial.title);

    expect(find.text('tutoriel · v1'), findsOneWidget);
    expect(find.text('Source : test'), findsOneWidget);
  });

  testWidgets('une erreur de chargement est signalée', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: UserScreen(repository: _FailingRepository())),
    );
    await _tap(tester, 'Jouer sans envoyer mes résultats');

    expect(find.text('Impossible de charger les journées.'), findsOneWidget);
  });

  testWidgets("quitter la boîte, une fois confirmé, ramène au choix de la "
      "journée", (tester) async {
    final sender = FakeSender();
    await _startTutorial(tester, pseudo: 'renard42', sender: sender);
    await _tap(tester, 'Quitter');

    expect(find.text('Quitter la journée ?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Quitter'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(InboxScreen), findsNothing);
    expect(
      find.text('Choisissez la même journée que votre binôme.'),
      findsOneWidget,
    );
    // Une partie abandonnée n'envoie aucun résultat.
    expect(sender.sent, isEmpty);
  });

  testWidgets('« Continuer » garde la journée en cours', (tester) async {
    await _startTutorial(tester);
    await _tap(tester, 'Quitter');
    await _tap(tester, 'Continuer');

    expect(find.text('Quitter la journée ?'), findsNothing);
    expect(find.byType(InboxScreen), findsOneWidget);
  });

  testWidgets('le retour Android demande aussi confirmation', (tester) async {
    await _startTutorial(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Quitter la journée ?'), findsOneWidget);
    expect(find.byType(InboxScreen), findsOneWidget);
  });

  testWidgets("le clavier ne revient pas au retour sur l'écran du pseudo", (
    tester,
  ) async {
    await _openUserScreen(tester);
    await tester.enterText(find.byType(TextField), 'renard42');
    await _tap(tester, "J'accepte et je continue");
    // Le retour système d'Android (bouton ou geste).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasFocus, isFalse);
  });

  testWidgets("un double appui rapide n'ouvre qu'un écran", (tester) async {
    final pushes = _PushCounter();
    await tester.pumpWidget(
      MaterialApp(
        home: UserScreen(repository: FakeRepository([tutorial])),
        navigatorObservers: [pushes],
      ),
    );
    await tester.enterText(find.byType(TextField), 'renard42');

    // Le Navigator ignore les appuis pendant l'ouverture d'un écran.
    await tester.tap(find.text("J'accepte et je continue"));
    await tester.tap(
      find.text("J'accepte et je continue"),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(tutorial.title));
    await tester.tap(find.text(tutorial.title), warnIfMissed: false);
    await tester.pumpAndSettle();

    // Le pseudo, le choix de la journée et la journée chargée.
    expect(pushes.count, 3);
  });

  testWidgets('un email ouvert perd son point « non lu »', (tester) async {
    await _openInbox(tester);
    expect(_unreadDot('Claire Martin'), findsOneWidget);

    // Ouvert puis refermé sans décider.
    await _tap(tester, 'Claire Martin');
    await _tap(tester, '‹ Boîte');
    expect(_unreadDot('Claire Martin'), findsNothing);
    expect(_unreadDot('Support Informatique'), findsOneWidget);

    // Ouvert par « Email suivant ».
    await _tap(tester, 'Claire Martin');
    await _tap(tester, 'Accepter');
    await _tap(tester, 'Email suivant');
    await _tap(tester, '‹ Boîte');
    expect(_unreadDot('Support Informatique'), findsNothing);
  });

  testWidgets("le corrigé n'apparaît qu'après la décision", (tester) async {
    await _openInbox(tester);
    await _tap(tester, 'Claire Martin');

    expect(find.text(_emails.first.explanation), findsNothing);

    await _tap(tester, 'Accepter');

    expect(find.text('Tutoriel : prenez votre temps'), findsOneWidget);
    expect(find.text('Bien vu !'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text(_emails.first.explanation), findsOneWidget);
    // Les identifiants que la DSI voit dans son référentiel.
    expect(find.textContaining('A3', findRichText: true), findsOneWidget);
  });

  testWidgets('le feedback dit si le timer est en pause', (tester) async {
    await tester.pumpWidget(MaterialApp(home: InboxScreen(scenario: timedDay)));
    await _tap(tester, 'Claire Martin');
    await _tap(tester, 'Accepter');

    expect(find.text('Timer en pause'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  group('le timer écoulé termine la journée', () {
    Future<TestClock> startTimedDay(WidgetTester tester) async {
      final clock = TestClock();
      await tester.pumpWidget(
        MaterialApp(
          home: InboxScreen(scenario: timedDay, clock: () => clock.now),
        ),
      );
      return clock;
    }

    Future<void> letTimeRunOut(WidgetTester tester, TestClock clock) async {
      clock.advance(const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    testWidgets('depuis la boîte de réception', (tester) async {
      final clock = await startTimedDay(tester);
      await letTimeRunOut(tester, clock);

      expect(find.text('Temps écoulé : journée terminée'), findsOneWidget);
      expect(find.text('0/4 · non atteint'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('depuis un email ouvert', (tester) async {
      final clock = await startTimedDay(tester);
      await _tap(tester, 'Claire Martin');
      await letTimeRunOut(tester, clock);

      expect(find.text('Temps écoulé : journée terminée'), findsOneWidget);
      // Un seul récapitulatif, même si la boîte en dessous a aussi son timer.
      expect(find.text(timedDay.title), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('un faux positif montre sa conséquence métier', (tester) async {
    await _openInbox(tester);
    await _tap(tester, 'Claire Martin');
    await _tap(tester, 'Signaler');

    expect(find.text('Pas tout à fait'), findsOneWidget);
    expect(find.text('-1'), findsOneWidget);
    expect(find.text(_emails.first.businessConsequence!), findsOneWidget);
  });

  testWidgets('un phishing accepté est signalé comme faux négatif', (
    tester,
  ) async {
    await _openInbox(tester);
    await _tap(tester, 'Support Informatique');
    await _tap(tester, 'Accepter');

    expect(find.textContaining('Faux négatif'), findsOneWidget);
    expect(find.textContaining('Faux positif'), findsNothing);
  });

  testWidgets("l'adresse de l'expéditeur est dans les détails", (tester) async {
    await _openInbox(tester);
    await _tap(tester, 'Support Informatique');

    expect(
      find.text(breakableAddress('support@n0rdaxis.example')),
      findsNothing,
    );

    await _tap(tester, 'Détails');

    expect(
      find.text(breakableAddress('support@n0rdaxis.example')),
      findsOneWidget,
    );
  });

  testWidgets('on joue tout le tutoriel sans faute', (tester) async {
    await _startTutorial(tester, pseudo: 'renard42');
    await _tap(tester, 'Claire Martin');

    for (final email in _emails) {
      expect(find.text(email.subject), findsOneWidget);
      await _tap(tester, email.expectedDecision.label);
      await _tap(
        tester,
        email == _emails.last ? 'Voir le récapitulatif' : 'Email suivant',
      );
    }

    expect(find.text(tutorial.title), findsOneWidget);
    expect(find.text('+8'), findsOneWidget);
    expect(find.text('5/5 · atteint'), findsOneWidget);

    await _tap(tester, 'Rejouer la journée');

    expect(find.text('Boîte de réception'), findsOneWidget);
    expect(find.text('0/5'), findsOneWidget);
    expect(_unreadDot('Claire Martin'), findsOneWidget);
  });

  group('en fin de journée, le résultat', () {
    testWidgets('est envoyé, une fois par partie', (tester) async {
      final sender = FakeSender();
      await _startTutorial(tester, pseudo: 'renard42', sender: sender);
      await _endDay(tester);

      expect(find.text('Résultats envoyés'), findsOneWidget);
      expect(sender.sent.single['pseudo'], 'renard42');
      expect(sender.sent.single['scenario_id'], 'tutoriel');

      await _tap(tester, 'Rejouer la journée');
      await _endDay(tester);

      expect(sender.sent, hasLength(2));
      expect(sender.sent[1]['id'], isNot(sender.sent[0]['id']));
    });

    testWidgets("attend sur le téléphone si l'envoi échoue", (tester) async {
      final sender = FakeSender()..online = false;
      await _startTutorial(tester, pseudo: 'renard42', sender: sender);
      await _endDay(tester);

      expect(
        find.text('Résultats enregistrés : envoi au prochain lancement'),
        findsOneWidget,
      );

      // Au lancement suivant de l'app.
      sender.online = true;
      await tester.runAsync(() => ResultOutbox(sender: sender).flush());
      expect(sender.sent.single['pseudo'], 'renard42');
    });

    testWidgets("n'est pas envoyé sans pseudo", (tester) async {
      final sender = FakeSender();
      await _startTutorial(tester, sender: sender);
      await _endDay(tester);

      expect(find.text('Partie sans envoi des résultats'), findsOneWidget);
      expect(sender.sent, isEmpty);
    });
  });

  testWidgets("le retour depuis le récapitulatif mène à l'accueil", (
    tester,
  ) async {
    // La vraie app, avec les journées embarquées dans les assets.
    await tester.pumpWidget(const CatchThePhishApp());
    await _tap(tester, 'Utilisateur');
    await _tap(tester, 'Jouer sans envoyer mes résultats');
    await _tap(tester, tutorial.title);
    await _tap(tester, 'Top départ');
    await _endDay(tester);
    // Le retour système d'Android (bouton ou geste).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(InboxScreen), findsNothing);
    expect(find.text('DSI'), findsOneWidget);
  });

  testWidgets('terminer la journée compte les emails non traités', (
    tester,
  ) async {
    await _openInbox(tester);
    await _endDay(tester);

    expect(find.text('0/5 · non atteint'), findsOneWidget);
    expect(find.text('5 emails'), findsOneWidget);
    // Un email non traité n'est pas compté comme une erreur.
    expect(find.textContaining('correct'), findsNothing);
    expect(find.text('non traité'), findsWidgets);
  });

  testWidgets('terminer la journée demande confirmation', (tester) async {
    await _openInbox(tester);
    await _tap(tester, 'Terminer la journée');
    expect(find.text('5 emails ne sont pas traités.'), findsOneWidget);

    await _tap(tester, 'Continuer');
    expect(find.text('Boîte de réception'), findsOneWidget);
    expect(find.byType(SummaryScreen), findsNothing);
  });

  testWidgets("l'Utilisateur tient sur un petit écran avec un texte agrandi", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _startTutorial(tester, pseudo: 'renard42');
    // La liste ne construit que les lignes proches de l'écran.
    await tester.scrollUntilVisible(
      find.text('Comptabilité Fournisseurs'),
      200,
    );
    await _tap(tester, 'Comptabilité Fournisseurs');
    await _tap(tester, 'Détails');
    await _tap(tester, 'Accepter');
    await _tap(tester, 'Email suivant');
    await _tap(tester, '‹ Boîte');
    await _endDay(tester);

    expect(tester.takeException(), isNull);
  });
}

/// Un chargement qui échoue, comme un fichier JSON mal formé.
class _FailingRepository implements UserScenarioRepository {
  const _FailingRepository();

  @override
  String get sourceLabel => 'test';

  @override
  Future<List<UserScenario>> loadAll() async => throw const FormatException();
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/app.dart';
import 'package:catch_the_phish/data/user_tutorial.dart';
import 'package:catch_the_phish/mail_theme.dart';
import 'package:catch_the_phish/models/game.dart';
import 'package:catch_the_phish/models/user_scenario.dart';
import 'package:catch_the_phish/screens/inbox_screen.dart';
import 'package:catch_the_phish/screens/user_screen.dart';
import 'package:catch_the_phish/widgets/mail_widgets.dart';

final _emails = userTutorial.emails;

/// Le tutoriel, mais en 5 minutes chrono.
final _timedDay = UserScenario(
  id: 'test',
  version: 1,
  day: 1,
  title: 'Journée test',
  emails: _emails,
  timeLimit: const Duration(minutes: 5),
);

/// Compte les écrans ouverts.
class _PushCounter extends NavigatorObserver {
  var count = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => count++;
}

/// Une horloge que le test avance à la main.
class _Clock {
  var now = DateTime(2026, 11, 30, 9);

  void advance(Duration duration) => now = now.add(duration);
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

Future<void> _openInbox(WidgetTester tester) =>
    tester.pumpWidget(const MaterialApp(home: InboxScreen()));

/// Touche un bouton, quitte à faire défiler l'écran pour l'atteindre.
Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  test('la matrice de score suit le plan', () {
    final phishing = _emails.firstWhere((email) => email.isPhishing);
    final legit = _emails.firstWhere((email) => !email.isPhishing);

    expect(phishing.pointsFor(Decision.report), 2);
    expect(phishing.pointsFor(Decision.accept), -2);
    expect(legit.pointsFor(Decision.accept), 1);
    expect(legit.pointsFor(Decision.report), -1);
    expect(userTutorial.maxScore, 8);
  });

  test('le temps de jeu ne compte ni le feedback ni le récapitulatif', () {
    final clock = _Clock();
    final game = Game(userTutorial, clock: () => clock.now);

    clock.advance(const Duration(seconds: 10));
    game.open(_emails[0]);
    clock.advance(const Duration(seconds: 20));
    game.decide(_emails[0], Decision.accept);
    clock.advance(const Duration(minutes: 1)); // lecture du feedback
    expect(game.elapsed, const Duration(seconds: 30));

    game.open(_emails[1]);
    clock.advance(const Duration(seconds: 5));
    game.finish();
    clock.advance(const Duration(minutes: 10)); // sur le récapitulatif
    expect(game.elapsed, const Duration(seconds: 35));
  });

  test('une décision est unique et son temps est noté', () {
    final clock = _Clock();
    final game = Game(userTutorial, clock: () => clock.now);
    final email = _emails.first;

    game.open(email);
    clock.advance(const Duration(seconds: 12));
    game.decide(email, Decision.accept);
    game.decide(email, Decision.report); // double appui

    expect(game.decisionFor(email), Decision.accept);
    expect(game.decisionsForResults, [
      {
        'email_id': email.id,
        'decision_taken': 'accept',
        'expected_decision': 'accept',
        'decision_time_ms': 12000,
      },
    ]);
  });

  test("le temps restant s'arrête à zéro", () {
    final clock = _Clock();
    final game = Game(_timedDay, clock: () => clock.now);

    clock.advance(const Duration(minutes: 4, seconds: 30));
    expect(game.remaining, const Duration(seconds: 30));

    clock.advance(const Duration(minutes: 10));
    expect(game.remaining, Duration.zero);
    expect(Game(userTutorial).remaining, isNull);
  });

  testWidgets('la pastille affiche le temps restant', (tester) async {
    final clock = _Clock();
    final game = Game(_timedDay, clock: () => clock.now);
    await tester.pumpWidget(MaterialApp(home: TimerPill(game: game)));
    expect(find.text('5:00'), findsOneWidget);

    clock.advance(const Duration(minutes: 4, seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:30'), findsOneWidget);

    // Arrête le chrono de la pastille.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('le feedback dit si le timer est en pause', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: InboxScreen(scenario: _timedDay)),
    );
    await _tap(tester, 'Claire Martin');
    await _tap(tester, 'Accepter');

    expect(find.text('Timer en pause'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('le tutoriel reprend le contenu validé', () {
    expect(_emails.map((email) => email.id).toSet(), hasLength(5));
    expect(_emails.map((email) => email.expectedDecision), [
      Decision.accept,
      Decision.report,
      Decision.accept,
      Decision.report,
      Decision.report,
    ]);
    for (final email in _emails) {
      // Un faux positif est toujours possible sur un email légitime.
      expect(email.businessConsequence != null, !email.isPhishing);
      for (final link in email.links) {
        expect(email.body, contains(link));
      }
    }
  });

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
    await tester.pumpWidget(const MaterialApp(home: UserScreen()));
    await tester.enterText(find.byType(TextField), 'Jean Dupont');
    await _tap(tester, "J'accepte et je continue");

    expect(
      find.text('2 à 20 caractères : lettres, chiffres, « - » ou « _ ».'),
      findsOneWidget,
    );
    expect(find.byType(InboxScreen), findsNothing);

    await tester.enterText(find.byType(TextField), 'renard42');
    await _tap(tester, "J'accepte et je continue");

    final inbox = tester.widget<InboxScreen>(find.byType(InboxScreen));
    expect(inbox.pseudo, 'renard42');
  });

  testWidgets("le clavier ne revient pas au retour sur l'écran du pseudo", (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: UserScreen()));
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
      MaterialApp(home: const UserScreen(), navigatorObservers: [pushes]),
    );
    await tester.enterText(find.byType(TextField), 'renard42');

    // Le Navigator ignore les appuis pendant l'ouverture d'un écran.
    await tester.tap(find.text("J'accepte et je continue"));
    await tester.tap(
      find.text("J'accepte et je continue"),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claire Martin'));
    await tester.tap(find.text('Claire Martin'), warnIfMissed: false);
    await tester.pumpAndSettle();

    // L'accueil, la boîte de réception et l'email.
    expect(pushes.count, 3);
  });

  testWidgets('on peut jouer sans envoyer ses résultats', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: UserScreen()));
    await _tap(tester, 'Jouer sans envoyer mes résultats');

    final inbox = tester.widget<InboxScreen>(find.byType(InboxScreen));
    expect(inbox.pseudo, isNull);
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
  });

  testWidgets('un faux positif montre sa conséquence métier', (tester) async {
    await _openInbox(tester);
    await _tap(tester, 'Claire Martin');
    await _tap(tester, 'Signaler');

    expect(find.text('Pas tout à fait'), findsOneWidget);
    expect(find.text('-1'), findsOneWidget);
    expect(find.text(_emails.first.businessConsequence!), findsOneWidget);
  });

  testWidgets("l'adresse de l'expéditeur est dans les détails", (tester) async {
    await _openInbox(tester);
    await _tap(tester, 'Support Informatique');

    expect(find.text('support@n0rdaxis.example'), findsNothing);

    await _tap(tester, 'Détails');

    expect(find.text('support@n0rdaxis.example'), findsOneWidget);
  });

  testWidgets('on joue tout le tutoriel sans faute', (tester) async {
    await _openInbox(tester);
    await _tap(tester, 'Claire Martin');

    for (final email in _emails) {
      expect(find.text(email.subject), findsOneWidget);
      await _tap(tester, email.expectedDecision.label);
      await _tap(
        tester,
        email == _emails.last ? 'Voir le récapitulatif' : 'Email suivant',
      );
    }

    expect(find.text('Fin · Tutoriel'), findsOneWidget);
    expect(find.text('+8'), findsOneWidget);
    expect(find.text('5/5 traités'), findsOneWidget);

    await _tap(tester, 'Rejouer la journée');

    expect(find.text('Boîte de réception'), findsOneWidget);
    expect(find.text('0/5'), findsOneWidget);
    expect(_unreadDot('Claire Martin'), findsOneWidget);
  });

  testWidgets("le retour depuis le récapitulatif mène à l'accueil", (
    tester,
  ) async {
    await tester.pumpWidget(const CatchThePhishApp());
    await _tap(tester, 'Utilisateur');
    await _tap(tester, 'Jouer sans envoyer mes résultats');
    await _tap(tester, 'Terminer la journée');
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
    await _tap(tester, 'Terminer la journée');

    expect(find.text('0/5 traités'), findsOneWidget);
    expect(find.text('5 emails'), findsOneWidget);
  });

  testWidgets("l'Utilisateur tient sur un petit écran avec un texte agrandi", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const MaterialApp(home: UserScreen()));
    await tester.enterText(find.byType(TextField), 'renard42');
    await _tap(tester, "J'accepte et je continue");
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
    await _tap(tester, 'Terminer la journée');

    expect(tester.takeException(), isNull);
  });
}

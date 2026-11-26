import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/user/game.dart';
import 'package:catch_the_phish/user/mail_widgets.dart';
import 'package:catch_the_phish/user/user_scenario.dart';

import 'helpers.dart';

void main() {
  final emails = tutorial.emails;

  test('le temps de jeu ne compte ni le feedback ni le récapitulatif', () {
    final clock = TestClock();
    final game = Game(tutorial, clock: () => clock.now);

    clock.advance(const Duration(seconds: 10));
    game.open(emails[0]);
    clock.advance(const Duration(seconds: 20));
    game.decide(emails[0], Decision.accept);
    clock.advance(const Duration(minutes: 1)); // lecture du feedback
    expect(game.elapsed, const Duration(seconds: 30));

    game.open(emails[1]);
    clock.advance(const Duration(seconds: 5));
    game.finish();
    clock.advance(const Duration(minutes: 10)); // sur le récapitulatif
    expect(game.elapsed, const Duration(seconds: 35));
  });

  test('une décision est unique et son temps est noté', () {
    final clock = TestClock();
    final game = Game(tutorial, clock: () => clock.now);
    final email = emails.first;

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

  test('le résultat suit le format de resultats_parties', () {
    final clock = TestClock();
    final game = Game(tutorial, pseudo: 'renard42', clock: () => clock.now);

    game.open(emails[0]);
    clock.advance(const Duration(seconds: 12));
    game.decide(emails[0], Decision.accept);
    game.finish();

    expect(game.resultRow, {
      'id': game.id,
      'pseudo': 'renard42',
      'scenario_id': 'tutoriel',
      'scenario_version': 1,
      'played_at': DateTime(2026, 11, 30, 9).toUtc().toIso8601String(),
      'duration_seconds': 12,
      'score': 1,
      'quota_reached': false,
      'timer_expired': false,
      'decisions': game.decisionsForResults,
    });
    // Un UUID, comme l'exige la colonne `id`.
    expect(game.id, matches(RegExp(r'^[0-9a-f-]{36}$')));
  });

  test('sans pseudo, aucun résultat à envoyer', () {
    expect(Game(tutorial).resultRow, isNull);
  });

  test('rejouer la journée est une nouvelle partie', () {
    final game = Game(tutorial, pseudo: 'renard42');
    final firstId = game.id;

    game.restart();

    expect(game.id, isNot(firstId));
  });

  test("le temps restant s'arrête à zéro", () {
    final clock = TestClock();
    final game = Game(timedDay, clock: () => clock.now);

    clock.advance(const Duration(minutes: 4, seconds: 30));
    expect(game.remaining, const Duration(seconds: 30));

    clock.advance(const Duration(minutes: 10));
    expect(game.remaining, Duration.zero);
    expect(Game(tutorial).remaining, isNull);
  });

  test('le timer expire, mais pas pendant le feedback', () {
    final clock = TestClock();
    final game = Game(timedDay, clock: () => clock.now);

    game.open(emails[0]);
    clock.advance(const Duration(minutes: 4));
    game.decide(emails[0], Decision.accept);
    clock.advance(const Duration(minutes: 3)); // lecture du feedback
    expect(game.timerExpired, isFalse);

    game.resume();
    clock.advance(const Duration(minutes: 1));
    expect(game.timerExpired, isTrue);
    expect(Game(tutorial).timerExpired, isFalse);
  });

  test('le quota compte les emails traités', () {
    final game = Game(timedDay);

    for (final email in emails.take(3)) {
      game.decide(email, Decision.accept);
    }
    expect(game.quotaReached, isFalse);

    game.decide(emails[3], Decision.report);
    expect(game.quotaReached, isTrue);
  });

  testWidgets('la pastille affiche le temps restant', (tester) async {
    final clock = TestClock();
    final game = Game(timedDay, clock: () => clock.now);
    await tester.pumpWidget(MaterialApp(home: TimerPill(game: game)));
    expect(find.text('5:00'), findsOneWidget);

    clock.advance(const Duration(minutes: 4, seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:30'), findsOneWidget);

    // Arrête le chrono de la pastille.
    await tester.pumpWidget(const SizedBox());
  });
}

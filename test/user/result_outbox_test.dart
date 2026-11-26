import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catch_the_phish/user/result_outbox.dart';

import 'helpers.dart';

void main() {
  late FakeSender sender;
  late ResultOutbox outbox;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sender = FakeSender();
    outbox = ResultOutbox(sender: sender);
  });

  test('un résultat envoyé quitte la file', () async {
    expect(await outbox.submit({'id': 'a', 'score': 3}), isTrue);

    expect(sender.sent, [
      {'id': 'a', 'score': 3},
    ]);
    expect(await outbox.flush(), 0);
    expect(sender.sent, hasLength(1));
  });

  test("un échec garde le résultat pour l'essai suivant", () async {
    sender.online = false;
    expect(await outbox.submit({'id': 'a'}), isFalse);
    expect(await outbox.flush(), 1);

    // Au lancement suivant, une nouvelle file relit le même stockage.
    sender.online = true;
    expect(await ResultOutbox(sender: sender).flush(), 0);
    expect(sender.sent.single['id'], 'a');
  });

  test("la même partie n'est mise en attente qu'une fois", () async {
    sender.online = false;
    await outbox.add({'id': 'a'});
    await outbox.add({'id': 'a'});
    sender.online = true;
    await outbox.flush();

    expect(sender.sent, hasLength(1));
  });

  test("un résultat refusé ne bloque pas les autres", () async {
    final picky = _RefusesA();
    final outbox = ResultOutbox(sender: picky);
    await outbox.add({'id': 'a'});

    expect(await outbox.submit({'id': 'b'}), isTrue);
    expect(picky.sent.single['id'], 'b');
    expect(await outbox.flush(), 1);
  });
}

/// Refuse toujours la partie « a ».
class _RefusesA extends FakeSender {
  @override
  Future<void> send(Map<String, dynamic> row) async {
    if (row['id'] == 'a') throw Exception('refusé');
    await super.send(row);
  }
}

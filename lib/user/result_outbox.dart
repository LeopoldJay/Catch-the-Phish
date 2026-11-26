import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Envoie une ligne de `resultats_parties`. Lève une exception en cas d'échec.
abstract interface class ResultSender {
  Future<void> send(Map<String, dynamic> row);
}

/// Envoi vers Supabase. La table est en insertion seule : on ne relit rien.
class SupabaseResultSender implements ResultSender {
  const SupabaseResultSender();

  /// Code Postgres d'un doublon de clé primaire.
  static const _duplicate = '23505';

  @override
  Future<void> send(Map<String, dynamic> row) async {
    try {
      await Supabase.instance.client.from('resultats_parties').insert(row);
    } on PostgrestException catch (error) {
      // Cette partie est déjà en base (un envoi précédent a réussi sans que
      // l'app le sache) : c'est un succès.
      if (error.code != _duplicate) rethrow;
    }
  }
}

/// File d'attente des résultats, gardée sur le téléphone tant que l'envoi
/// n'a pas réussi : pas de réseau, Supabase non configuré…
class ResultOutbox {
  const ResultOutbox({this.sender = const SupabaseResultSender()});

  final ResultSender sender;

  static const _key = 'result_outbox';

  Future<List<Map<String, dynamic>>> _read(SharedPreferences prefs) async => [
    for (final row in prefs.getStringList(_key) ?? const <String>[])
      jsonDecode(row) as Map<String, dynamic>,
  ];

  Future<void> _write(
    SharedPreferences prefs,
    List<Map<String, dynamic>> rows,
  ) => prefs.setStringList(_key, [for (final row in rows) jsonEncode(row)]);

  /// Met une partie en attente. Son `id` l'identifie : l'ajouter deux fois
  /// ne la compte qu'une fois.
  Future<void> add(Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();
    final rows = await _read(prefs);
    if (rows.any((queued) => queued['id'] == row['id'])) return;
    await _write(prefs, [...rows, row]);
  }

  /// Met une partie en attente, puis tente l'envoi. `true` si elle est
  /// partie, `false` si elle attend encore sur le téléphone.
  Future<bool> submit(Map<String, dynamic> row) async {
    await add(row);
    await flush();
    final prefs = await SharedPreferences.getInstance();
    final rows = await _read(prefs);
    return !rows.any((queued) => queued['id'] == row['id']);
  }

  /// Essaie d'envoyer chaque partie en attente. Renvoie le nombre de parties
  /// qui restent à envoyer.
  Future<int> flush() async {
    final prefs = await SharedPreferences.getInstance();
    var remaining = 0;
    for (final row in await _read(prefs)) {
      try {
        await sender.send(row);
        // On relit la file : une partie a pu s'ajouter pendant l'envoi.
        final rows = await _read(prefs);
        await _write(prefs, [
          for (final queued in rows)
            if (queued['id'] != row['id']) queued,
        ]);
      } catch (_) {
        remaining++;
      }
    }
    return remaining;
  }
}

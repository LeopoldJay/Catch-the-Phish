// Écrit le SQL qui publie les scénarios de `assets/scenarios/` dans Supabase.
//
//   dart run tool/publish_sql.dart
//
// Le résultat se colle dans l'éditeur SQL du dashboard : aucune clé secrète
// n'est nécessaire. Une version déjà publiée n'est jamais modifiée
// (`on conflict do nothing`) : pour corriger un scénario, on augmente sa
// `version` dans le JSON.
import 'dart:convert';
import 'dart:io';

const tables = {
  'assets/scenarios/user': 'scenario_utilisateur',
  'assets/scenarios/dsi': 'scenario_dsi',
};

/// Une chaîne SQL : les apostrophes sont doublées.
String quote(String text) => "'${text.replaceAll("'", "''")}'";

void main() {
  for (final MapEntry(key: folder, value: table) in tables.entries) {
    final directory = Directory(folder);
    if (!directory.existsSync()) continue;

    final files =
        directory
            .listSync()
            .whereType<File>()
            .where((file) => file.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      final scenario =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final content = jsonEncode(scenario);
      if (content.contains(r'$json$')) {
        stderr.writeln('${file.path} : contient « \$json\$ », non publiable.');
        exit(1);
      }

      stdout.writeln('-- ${file.path}');
      stdout.writeln(
        'insert into public.$table (id, version, title, content) values (\n'
        '  ${quote(scenario['id'] as String)},\n'
        '  ${scenario['version'] as int},\n'
        '  ${quote(scenario['title'] as String)},\n'
        '  \$json\$$content\$json\$::jsonb\n'
        ') on conflict (id, version) do nothing;\n',
      );
    }
  }
}

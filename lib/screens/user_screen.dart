import 'package:flutter/material.dart';

import '../user/day_screens.dart';
import '../user/mail_theme.dart';
import '../user/mail_widgets.dart';
import '../user/result_outbox.dart';
import '../user/user_scenario_repository.dart';

/// Ce que le jeu collecte, affiché avant le consentement (RGPD).
const _collectedData = [
  ('Finalité', 'Analyse pédagogique des décisions'),
  ('Données', 'Un pseudo, vos décisions et leur durée'),
  ('Conservation', 'Supprimées le 31/12/2026 · hébergement UE'),
  ('Suppression sur demande', "Indiquez votre pseudo à l'équipe projet"),
];

/// 2 à 20 lettres, chiffres, « - » ou « _ ». Ni espace (même au début ou à
/// la fin), ni autre caractère spécial.
bool isValidPseudo(String pseudo) => RegExp(
  r'^[\w\-àâçéèêëîïôûùüÿ]{2,20}$',
  caseSensitive: false,
).hasMatch(pseudo);

/// Entrée du rôle Utilisateur : ce qui est collecté, son pseudo et son
/// consentement. Il peut aussi jouer sans envoyer ses résultats.
class UserScreen extends StatefulWidget {
  const UserScreen({
    super.key,
    this.repository = const AssetUserScenarioRepository(),
    this.outbox = const ResultOutbox(),
  });

  final UserScenarioRepository repository;

  /// La file d'envoi des résultats (fausse dans les tests).
  final ResultOutbox outbox;

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final _pseudo = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _pseudo.dispose();
    super.dispose();
  }

  /// Passe au choix de la journée. Sans pseudo, les résultats ne seront pas
  /// envoyés.
  void _play(String? pseudo) {
    // Sinon le champ reprend le focus au retour et rouvre le clavier.
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DayScreen(
          repository: widget.repository,
          outbox: widget.outbox,
          pseudo: pseudo,
        ),
      ),
    );
  }

  void _accept() {
    if (isValidPseudo(_pseudo.text)) {
      _play(_pseudo.text);
    } else {
      setState(() => _showError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final valid = isValidPseudo(_pseudo.text);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFD9D9DE)),
    );

    return Theme(
      data: mailTheme,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const MailBackBar('‹ Rôle'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      const Text(
                        'Avant de jouer',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Vos résultats servent à un projet de M1. Voici ce '
                        'qui est collecté.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: MailColors.textSoft,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: MailColors.fill,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            for (final (index, (label, value))
                                in _collectedData.indexed) ...[
                              if (index > 0)
                                const Divider(
                                  height: 1,
                                  color: MailColors.border,
                                ),
                              _DataLine(label, value),
                            ],
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 6,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: SectionLabel('Pseudo'),
                          ),
                          TextField(
                            controller: _pseudo,
                            maxLength: 20,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.done,
                            style: const TextStyle(fontSize: 17),
                            // Met à jour le bouton et l'erreur à chaque lettre.
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) => _accept(),
                            decoration: InputDecoration(
                              hintText: 'ex. renard42',
                              helperText: "N'utilisez pas votre vrai nom.",
                              errorText: _showError && !valid
                                  ? '2 à 20 caractères : lettres, chiffres, « - » ou « _ ».'
                                  : null,
                              counterText: '',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
                              ),
                              border: border,
                              enabledBorder: border,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    // Reste cliquable : sans pseudo valide, il montre l'erreur.
                    Opacity(
                      opacity: valid ? 1 : 0.45,
                      child: MailPrimaryButton(
                        "J'accepte et je continue",
                        onPressed: _accept,
                      ),
                    ),
                    MailTextButton(
                      'Jouer sans envoyer mes résultats',
                      fontSize: 16,
                      onPressed: () => _play(null),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DataLine extends StatelessWidget {
  const _DataLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: MailColors.textMuted),
          ),
          Text(value, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}

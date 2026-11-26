import 'package:flutter/material.dart';

import '../dsi/dsi_home_screen.dart';
import '../dsi/dsi_scenario_repository.dart';
import '../dsi/dsi_widgets.dart';
import '../theme.dart';

/// Entrée du rôle DSI : rappelle le rôle, puis ouvre le poste.
class DsiScreen extends StatelessWidget {
  const DsiScreen({
    super.key,
    this.repository = const AssetDsiScenarioRepository(),
  });

  final DsiScenarioRepository repository;

  static const _steps = [
    "L'utilisateur reçoit les emails de la journée. Vous ne les voyez pas.",
    'Ce terminal contient le référentiel du jour : domaines de confiance, '
        "annuaire, procédures et signaux d'alerte.",
    "Quand l'utilisateur vous décrit un email, cherchez la règle qui "
        "s'applique et dites-la à voix haute.",
    'Les entrées marquées NOUVEAU changent à chaque journée : signalez-les à '
        "l'utilisateur.",
  ];

  @override
  Widget build(BuildContext context) {
    return DsiTheme(
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DsiBar(title: 'Configuration du poste'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 12),
                  children: [
                    const DsiSectionHeader('Votre rôle : DSI'),
                    for (final (index, step) in _steps.indexed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: DsiColors.divider),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontFamily: AppFonts.mono,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                height: 1.45,
                                color: DsiColors.accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                step,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.45,
                                  color: DsiColors.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              ColoredBox(
                color: const Color(0xFF1C1C1C),
                child: DsiButtonRow(
                  buttons: [
                    DsiRowButton(
                      label: 'Retour',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    DsiRowButton(
                      label: 'Continuer',
                      primary: true,
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => DsiHomeScreen(repository: repository),
                        ),
                      ),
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

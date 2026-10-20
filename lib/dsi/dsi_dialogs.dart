import 'package:flutter/material.dart';

import '../theme.dart';
import 'dsi_scenario.dart';
import 'dsi_widgets.dart';

/// Choix de la journée à charger. Renvoie le [DsiScenario] retenu.
class DaySetupDialog extends StatefulWidget {
  const DaySetupDialog({super.key, required this.scenarios, this.selected});

  final List<DsiScenario> scenarios;
  final DsiScenario? selected;

  @override
  State<DaySetupDialog> createState() => _DaySetupDialogState();
}

class _DaySetupDialogState extends State<DaySetupDialog> {
  late DsiScenario? _selected = widget.selected ?? widget.scenarios.firstOrNull;

  /// « 3 nouveautés », ou `null` s'il n'y en a aucune.
  String? _news(DsiScenario scenario) {
    final news = scenario.newEntries.length;
    if (news == 0) return null;
    return '$news nouveauté${news > 1 ? 's' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    return DsiDialog(
      title: 'Référentiel du jour',
      buttons: [
        DsiRowButton(
          label: 'Annuler',
          onPressed: () => Navigator.of(context).pop(),
        ),
        if (_selected != null)
          DsiRowButton(
            label: 'Charger',
            onPressed: () => Navigator.of(context).pop(_selected),
          ),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            widget.scenarios.isEmpty
                ? 'Aucune journée disponible.'
                : "Choisissez la même journée que l'utilisateur.",
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.4,
              color: DsiColors.textSoft,
            ),
          ),
        ),
        for (final scenario in widget.scenarios)
          _DayRow(
            title: scenario.title,
            subtitle: _news(scenario),
            selected: scenario == _selected,
            onTap: () => setState(() => _selected = scenario),
          ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? DsiColors.accent : const Color(0xFF777777);
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 17, color: Colors.white),
                    ),
                    if (subtitle case final subtitle?) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: DsiColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: selected
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Affiche le code de version à comparer à l'oral, puis donne le top départ.
class DayLoadedDialog extends StatelessWidget {
  const DayLoadedDialog({
    super.key,
    required this.scenario,
    required this.sourceLabel,
  });

  final DsiScenario scenario;
  final String sourceLabel;

  @override
  Widget build(BuildContext context) {
    return DsiDialog(
      title: 'Journée chargée',
      buttons: [
        DsiRowButton(
          label: 'Top départ',
          primary: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  border: Border.all(color: const Color(0xFF3A3A3A)),
                ),
                child: Text(
                  scenario.versionCode,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppFonts.mono,
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Vérifiez à l'oral que l'utilisateur voit le même code.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.45,
                  color: Color(0xFFD0D0D0),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Source : $sourceLabel',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: DsiColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Demande confirmation avant une action qui fait perdre la journée en cours.
/// Renvoie `true` si la DSI confirme.
class DsiConfirmDialog extends StatelessWidget {
  const DsiConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    return DsiDialog(
      title: title,
      buttons: [
        DsiRowButton(
          label: 'Annuler',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        DsiRowButton(
          label: confirmLabel,
          primary: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 15.5,
              height: 1.45,
              color: Color(0xFFD0D0D0),
            ),
          ),
        ),
      ],
    );
  }
}

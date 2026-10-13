import 'package:flutter/material.dart';

import 'dsi_app.dart';
import 'dsi_session.dart';
import 'dsi_widgets.dart';

/// Une vue du référentiel : une rubrique, ou les nouveautés du jour.
class DsiAppScreen extends StatelessWidget {
  const DsiAppScreen({super.key, required this.app, required this.session});

  final DsiApp app;
  final DsiSession session;

  @override
  Widget build(BuildContext context) {
    final scenario = session.scenario!;
    final tab = app.tab;
    final entries = tab == null ? scenario.newEntries : scenario.entriesOf(tab);

    return DsiTheme(
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DsiBar(
                title: app.label,
                large: true,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: IconButton.filled(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Retour au poste',
                    iconSize: 30,
                    constraints: const BoxConstraints(
                      minWidth: 56,
                      minHeight: 56,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF3A3A3A),
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_back_ios_new),
                  ),
                ),
                trailing: session.limit == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            DsiTimerText(
                              session: session,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            const Text(
                              'INDICATIF',
                              style: TextStyle(
                                fontSize: 10,
                                color: DsiColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    DsiSectionHeader('${app.section} · ${entries.length}'),
                    if (entries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 30,
                        ),
                        child: Text(
                          tab == null
                              ? "Rien de nouveau aujourd'hui."
                              : 'Aucune entrée.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: DsiColors.textMuted,
                          ),
                        ),
                      ),
                    for (final entry in entries)
                      ReferentialEntryTile(
                        entry: entry,
                        // Dans les nouveautés, tout est nouveau : on rappelle
                        // plutôt la rubrique de chaque entrée.
                        showNewBadge: tab != null,
                        showTab: tab == null,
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

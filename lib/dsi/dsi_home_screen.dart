import 'package:flutter/material.dart';

import 'dsi_app.dart';
import 'dsi_app_screen.dart';
import 'dsi_dialogs.dart';
import 'dsi_scenario.dart';
import 'dsi_scenario_repository.dart';
import 'dsi_session.dart';
import 'dsi_widgets.dart';

/// Le poste de la DSI : timer indicatif et lanceur d'applications vers le
/// référentiel du jour.
class DsiHomeScreen extends StatefulWidget {
  const DsiHomeScreen({super.key, required this.repository});

  final DsiScenarioRepository repository;

  @override
  State<DsiHomeScreen> createState() => _DsiHomeScreenState();
}

class _DsiHomeScreenState extends State<DsiHomeScreen> {
  final _session = DsiSession();
  late final Future<List<DsiScenario>> _scenarios = widget.repository.loadAll();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _chooseDay());
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DsiTheme(
        child: DsiConfirmDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
        ),
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _chooseDay() async {
    final List<DsiScenario> scenarios;
    try {
      scenarios = await _scenarios;
    } on Object {
      if (mounted) _toast('Impossible de charger les journées.');
      return;
    }
    if (!mounted) return;

    final scenario = await showDialog<DsiScenario>(
      context: context,
      builder: (_) => DsiTheme(
        child: DaySetupDialog(
          scenarios: scenarios,
          selected: _session.scenario,
        ),
      ),
    );
    if (scenario == null || !mounted) return;

    _session.load(scenario);
    // Le top départ est le seul moyen de fermer : il lance le timer.
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DsiTheme(
        child: PopScope(
          canPop: false,
          child: DayLoadedDialog(
            scenario: scenario,
            sourceLabel: widget.repository.sourceLabel,
          ),
        ),
      ),
    );
    _session.start(DateTime.now());
  }

  Future<void> _changeDay() async {
    if (_session.scenario != null) {
      final confirmed = await _confirm(
        title: 'Changer de journée ?',
        message: 'La journée en cours sera fermée et son timer remis à zéro.',
        confirmLabel: 'Changer',
      );
      if (!confirmed || !mounted) return;
    }
    await _chooseDay();
  }

  Future<void> _quit() async {
    final confirmed = await _confirm(
      title: 'Quitter le rôle DSI ?',
      message: _session.scenario == null
          ? 'Vous reviendrez au choix du rôle.'
          : 'Vous reviendrez au choix du rôle. La journée en cours et son '
                'timer seront perdus.',
      confirmLabel: 'Quitter',
    );
    if (confirmed && mounted) Navigator.of(context).pop();
  }

  void _open(DsiApp app) {
    if (_session.scenario == null) {
      _toast("Chargez d'abord la journée");
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DsiAppScreen(app: app, session: _session),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DsiTheme(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _quit();
        },
        child: Scaffold(
          backgroundColor: DsiColors.wallpaper,
          body: Stack(
            children: [
              const Positioned.fill(child: _Wallpaper()),
              SafeArea(
                child: ListenableBuilder(
                  listenable: _session,
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DsiBar(
                        title: 'Poste DSI',
                        subtitle: _session.scenario?.title,
                        color: const Color(0x73000000),
                        trailing: Padding(
                          padding: const EdgeInsets.only(left: 8, right: 6),
                          child: PopupMenuButton<VoidCallback>(
                            tooltip: 'Menu',
                            color: DsiColors.panel,
                            shape: const Border.fromBorderSide(
                              BorderSide(color: DsiColors.panelBorder),
                            ),
                            onSelected: (action) => action(),
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: _changeDay,
                                child: const Text('Changer de journée'),
                              ),
                              PopupMenuItem(
                                value: _quit,
                                child: const Text('Quitter le rôle DSI'),
                              ),
                            ],
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x33FFFFFF),
                                border: Border.all(color: DsiColors.accent),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.menu,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Menu',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _TimerPanel(session: _session),
                                  _AppGrid(session: _session, onOpen: _open),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerPanel extends StatelessWidget {
  const _TimerPanel({required this.session});

  final DsiSession session;

  String get _caption {
    if (session.scenario == null) return 'Aucune journée chargée';
    if (session.limit == null) return 'Journée sans timer';
    if (!session.started) return 'En attente du top départ';
    return "Timer indicatif · le vrai timer est chez l'utilisateur";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 16, 14, 18),
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      decoration: BoxDecoration(
        color: const Color(0x73000000),
        border: Border.all(color: const Color(0x1FFFFFFF)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: DsiTimerText(
              session: session,
              style: const TextStyle(
                fontSize: 58,
                height: 1,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.2,
                color: Color(0xFFE8F4F8),
                shadows: [Shadow(color: Color(0x8033B5E5), blurRadius: 6)],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _caption,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFFB8CCCC)),
          ),
        ],
      ),
    );
  }
}

class _AppGrid extends StatelessWidget {
  const _AppGrid({required this.session, required this.onOpen});

  final DsiSession session;
  final ValueChanged<DsiApp> onOpen;

  @override
  Widget build(BuildContext context) {
    final news = session.scenario?.newEntries.length ?? 0;
    // Avec un texte très agrandi, deux colonnes laissent la place aux libellés.
    final columns = MediaQuery.textScalerOf(context).scale(12.5) > 17 ? 2 : 4;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / columns;
          return Wrap(
            runSpacing: 20,
            children: [
              for (final app in DsiApp.values)
                SizedBox(
                  width: width,
                  child: _AppTile(
                    label: app.label,
                    glyph: app.glyph,
                    colors: app.colors,
                    badge: app == DsiApp.news && news > 0 ? news : null,
                    onTap: () => onOpen(app),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AppTile extends StatelessWidget {
  const _AppTile({
    required this.label,
    required this.glyph,
    required this.colors,
    required this.onTap,
    this.badge,
  });

  final String label;
  final String glyph;
  final List<int> colors;
  final VoidCallback onTap;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: badge == null ? label : '$label, $badge',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  DsiAppIcon(glyph: glyph, colors: colors),
                  if (badge case final badge?)
                    Positioned(
                      top: -6,
                      right: -6,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 19,
                          minHeight: 19,
                        ),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC62A1C),
                          border: Border.all(color: Colors.white, width: 1.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$badge',
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.2,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Color(0xE6000000),
                      offset: Offset(0, 1),
                      blurRadius: 2,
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

/// Fond d'écran du terminal : des halos colorés sur fond sombre.
class _Wallpaper extends StatelessWidget {
  const _Wallpaper();

  static const _halos = [
    (Alignment(0.7, -0.45), 0.75, Color(0xBF50DC96)),
    (Alignment(-1.2, 0.5), 0.8, Color(0xCC96508C)),
    (Alignment(0.3, 0.55), 0.65, Color(0xD9E66E82)),
    (Alignment(1.0, 0.25), 0.6, Color(0xBFEBD778)),
    (Alignment(-1.0, -0.8), 0.55, Color(0x99147878)),
  ];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final (center, radius, color) in _halos)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: center,
                  radius: radius,
                  colors: [color, color.withValues(alpha: 0)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

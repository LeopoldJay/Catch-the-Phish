import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'backend.dart';
import 'user/result_outbox.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initBackend();
  // Nouvel essai pour les résultats restés en attente, sans retarder l'app.
  unawaited(const ResultOutbox().flush());
  runApp(const CatchThePhishApp());
}

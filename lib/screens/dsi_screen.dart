import 'package:flutter/material.dart';

/// La DSI : consulte le référentiel du jour. Écran vide pour l'instant.
class DsiScreen extends StatelessWidget {
  const DsiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DSI')),
      body: const SizedBox.expand(),
    );
  }
}

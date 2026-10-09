import 'package:flutter/material.dart';

/// L'Utilisateur : traite la boîte mail. Écran vide pour l'instant.
class UserScreen extends StatelessWidget {
  const UserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Utilisateur')),
      body: const SizedBox.expand(),
    );
  }
}

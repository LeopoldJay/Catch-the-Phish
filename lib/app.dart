import 'package:flutter/material.dart';

import 'screens/role_selection_screen.dart';
import 'theme.dart';

const appName = 'Catch the Phish';

class CatchThePhishApp extends StatelessWidget {
  const CatchThePhishApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const RoleSelectionScreen(),
    );
  }
}

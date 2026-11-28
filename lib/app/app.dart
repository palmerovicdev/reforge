import 'package:material_ui/material_ui.dart';

import 'route/router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      // TODO 2026-11-28, victorpalmero: add theme config
      // TODO 2026-11-28, victorpalmero: add localization config
      debugShowCheckedModeBanner: false,
    );
  }
}
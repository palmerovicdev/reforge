import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'route/router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // TODO 2026-11-28, victorpalmero: add theme config
      debugShowCheckedModeBanner: false,
    );
  }
}

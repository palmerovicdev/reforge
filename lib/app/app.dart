import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/di/injector.dart';
import 'package:reforge/app/theme/presentation/app_theme.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_bloc.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_state.dart';
import 'package:reforge/core/l10n/app_localizations.dart';

import 'routing/app_router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<AppThemeBloc>()),
      ],
      child: _BuildApp(),
    );
  }
}

class _BuildApp extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppThemeBloc, AppThemeState>(
      builder: (context, state) {
        var theme = state.themeState.dataLastOrDef;

        return MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: light(theme),
          darkTheme: dark(theme),
          themeMode: theme.themeMode,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

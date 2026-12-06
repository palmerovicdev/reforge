import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/di/injector.dart';
import 'package:reforge/core/l10n/app_localizations.dart';
import 'package:reforge/features/theme/presentation/cubit/app_theme_cubit.dart';
import 'package:reforge/features/theme/presentation/cubit/app_theme_state.dart';

import 'routing/app_router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AppThemeCubit>()),
      ],
      child: _BuildApp(),
    );
  }
}

class _BuildApp extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppThemeCubit, AppThemeState>(
      builder: (context, state) {
        var theme = state.themeState.dataLastOrDef;

        return MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: FlexThemeData.light(
            scheme: theme.scheme,
            subThemesData: FlexSubThemesData(
              interactionEffects: true,
              tintedDisabledControls: true,
              useM2StyleDividerInM3: true,
              defaultRadius: 4.0,
              inputDecoratorRadius: 8.0,
              searchBarRadius: 8.0,
              searchViewRadius: 8.0,
              inputDecoratorBorderType: FlexInputBorderType.outline,
              inputDecoratorIsDense: theme.denseTextFields,
              alignedDropdown: true,
              navigationRailUseIndicator: true,
            ),
            visualDensity: theme.flexSchemeVisualDensity.density,
          ),
          darkTheme: FlexThemeData.dark(
            scheme: theme.scheme,
            subThemesData: FlexSubThemesData(
              interactionEffects: true,
              tintedDisabledControls: true,
              blendOnColors: true,
              useM2StyleDividerInM3: true,
              defaultRadius: 4.0,
              inputDecoratorRadius: 8.0,
              searchBarRadius: 8.0,
              searchViewRadius: 8.0,
              inputDecoratorBorderType: FlexInputBorderType.outline,
              inputDecoratorIsDense: theme.denseTextFields,
              alignedDropdown: true,
              navigationRailUseIndicator: true,
            ),
            darkIsTrueBlack: theme.trueBlack,
            visualDensity: theme.flexSchemeVisualDensity.density,
          ),
          themeMode: theme.themeMode,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/di/injector.dart';
import 'package:reforge/core/l10n/app_localizations.dart';
import 'package:reforge/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:reforge/features/theme/presentation/cubit/theme_state.dart';

import 'routing/app_router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ThemeCubit>()),
      ],
      child: _BuildApp(),
    );
  }
}

class _BuildApp extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: FlexThemeData.light(
            scheme: state.scheme,
            subThemesData: FlexSubThemesData(
              interactionEffects: true,
              tintedDisabledControls: true,
              useM2StyleDividerInM3: true,
              defaultRadius: 4.0,
              inputDecoratorRadius: 8.0,
              searchBarRadius: 8.0,
              searchViewRadius: 8.0,
              inputDecoratorBorderType: FlexInputBorderType.outline,
              inputDecoratorIsDense: state.denseTextFields,
              alignedDropdown: true,
              navigationRailUseIndicator: true,
            ),
            visualDensity: state.flexSchemeVisualDensity,
          ),
          darkTheme: FlexThemeData.dark(
            scheme: state.scheme,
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
              inputDecoratorIsDense: state.denseTextFields,
              alignedDropdown: true,
              navigationRailUseIndicator: true,
            ),
            darkIsTrueBlack: state.trueBlack,
            visualDensity: state.flexSchemeVisualDensity,
          ),
          themeMode: state.themeMode,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

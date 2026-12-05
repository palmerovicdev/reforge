import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/features/theme/application/use_cases/get_theme_use_case.dart';
import 'package:reforge/features/theme/application/use_cases/update_theme_use_case.dart';
import 'package:reforge/features/theme/infrastructure/tables/theme_table.dart';

import 'theme_state.dart';

@singleton
class ThemeCubit extends Cubit<ThemeState> {
  final GetThemeUseCase _getThemeUseCase;
  final UpdateThemeUseCase _updateThemeUseCase;

  new(
    this._getThemeUseCase,
    this._updateThemeUseCase,
  ) : super(ThemeState()) {
    _getThemeUseCase.call().then((theme) {
      emit(
        state.copyWith(
          themeMode: theme?.themeMode,
          denseTextFields: theme?.denseTextFields,
          flexSchemeVisualDensity: theme?.flexSchemeVisualDensity.density,
          scheme: theme?.scheme,
          trueBlack: theme?.trueBlack,
        ),
      );
    });
  }

  void changeTheme(ThemeState theme) {
    final themeData = ThemeEntityData(
      themeMode: theme.themeMode,
      denseTextFields: theme.denseTextFields,
      flexSchemeVisualDensity: VisualDensityType.fromDensity(
        theme.flexSchemeVisualDensity,
      ),
      scheme: theme.scheme,
      trueBlack: theme.trueBlack,
      id: 1,
    );
    _updateThemeUseCase.call(themeData);
    emit(theme);
  }
}

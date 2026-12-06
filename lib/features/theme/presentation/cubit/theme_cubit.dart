import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:reforge/features/theme/application/use_cases/get_theme_use_case.dart';
import 'package:reforge/features/theme/application/use_cases/update_theme_use_case.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';
import 'package:reforge/features/theme/infrastructure/tables/theme_table.dart';

import 'theme_state.dart';

@singleton
class ThemeCubit extends Cubit<ThemeState> {
  final GetThemeUseCase _getThemeUseCase;
  final UpdateThemeUseCase _updateThemeUseCase;

  new(
    this._getThemeUseCase,
    this._updateThemeUseCase,
  ) : super(ThemeState());

  void changeTheme(
    ThemeState theme, {
    bool shouldSync = false,
  }) {
    if (shouldSync) syncTheme(theme);
    emit(theme);
  }

  Future<void> syncTheme(ThemeState? themeState) async {

    if (themeState != null) {
      final themeData = ThemeModel(
        themeMode: themeState.themeMode,
        denseTextFields: themeState.denseTextFields,
        flexSchemeVisualDensity: VisualDensityType.fromDensity(
          themeState.flexSchemeVisualDensity,
        ),
        scheme: themeState.scheme,
        trueBlack: themeState.trueBlack,
        id: 1,
      );
      _updateThemeUseCase(themeData);
      return;
    }

    final theme = await _getThemeUseCase();
    emit(
      state.copyWith(
        themeMode: theme?.themeMode,
        denseTextFields: theme?.denseTextFields,
        flexSchemeVisualDensity: theme?.flexSchemeVisualDensity.density,
        scheme: theme?.scheme,
        trueBlack: theme?.trueBlack,
      ),
    );
  }
}

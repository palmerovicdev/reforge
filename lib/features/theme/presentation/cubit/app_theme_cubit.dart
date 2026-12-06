import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:reforge/core/constants/theme.dart';
import 'package:reforge/core/generics/error_state.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';
import 'package:reforge/features/theme/domain/repository/theme_repository.dart';
import 'package:reforge/features/theme/presentation/cubit/app_theme_state.dart';

@singleton
class AppThemeCubit extends Cubit<AppThemeState> {
  final ThemeRepository _themeRepository;

  late final StreamSubscription<ThemeModel?> _themeSubscription;

  new(
    this._themeRepository,
  ) : super(AppThemeState()) {
    _themeSubscription = _themeRepository.watchTheme().listen(
      (theme) {
        final currentTheme = state.themeState;
        emit(state.copyWith(themeState: currentTheme.withData(data: theme)));
      },
      onError: (error) {
        final currentTheme = state.themeState;
        // TODO 2026-12-6, victorpalmero: revisar parseo de errores
        /*emit(
          state.copyWith(
            themeState: currentTheme.withError(
              error: ErrorState(
                code: error.code,
                message: error.message,
              ),
            ),
          ),
        );*/
      },
    );
  }

  Future<void> changeTheme(
    AppThemeState state, {
    bool shouldSync = false,
  }) async {
    if (!shouldSync) {
      emit(state);
      return;
    }
    await syncTheme(state.themeState.dataLastOrDef);
  }

  Future<void> syncTheme(ThemeModel theme) async {
    try {
      await _themeRepository.setTheme(theme.copyWith(id: kThemeId));
    } catch (error) {
      final currentTheme = state.themeState;
      // TODO 2026-12-6, victorpalmero: revisar parseo de errores
      /*emit(
        state.copyWith(
          themeState: currentTheme.withError(
            error: ErrorState(
              code: error.code,
              message: error.message,
            ),
          ),
        ),
      );*/
    }
  }

  @override
  Future<void> close() async {
    await _themeSubscription.cancel();
    await super.close();
  }
}

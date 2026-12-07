import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:reforge/core/constants/theme.dart';
import 'package:reforge/core/error/exceptions/exception_mapper.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';
import 'package:reforge/features/theme/domain/repository/theme_repository.dart';
import 'package:reforge/features/theme/presentation/bloc/app_theme_event.dart';
import 'package:reforge/features/theme/presentation/bloc/app_theme_state.dart';

@singleton
class AppThemeBloc extends Bloc<AppThemeEvent, AppThemeState> {
  final ThemeRepository _themeRepository;

  late final StreamSubscription<ThemeModel?> _themeSubscription;
  ThemeModel? _failedTheme;

  new(
    this._themeRepository,
  ) : super(AppThemeState()) {
    _themeSubscription = _themeRepository.watchTheme().listen(
      (theme) => add(ChangeThemeEvent(theme)),
      onError: (Object error, StackTrace stack) =>
          add(ErrorEvent(mapException(error, stack))),
    );

    on<ChangeThemeEvent>(
      (event, emit) => _onChangeTheme(event, emit),
      transformer: restartable(),
    );

    on<RetryThemeSyncEvent>(
      (event, emit) => _onRetryThemeSync(event, emit),
      transformer: sequential(),
    );

    on<ErrorEvent>(
      (event, emit) => _onError(event, emit),
      transformer: sequential(),
    );
  }

  bool get canRetryLastSync => _failedTheme != null;

  @override
  Future<void> close() async {
    await _themeSubscription.cancel();
    await super.close();
  }

  void _onChangeTheme(
    ChangeThemeEvent event,
    Emitter<AppThemeState> emit,
  ) async {
    if (!event.shouldSync) {
      emit(
        state.withTheme(
          data: event.theme,
        ),
      );
      return;
    }
    await _syncTheme(event, emit);
  }

  void _onError(
    ErrorEvent event,
    Emitter<AppThemeState> emit,
  ) {
    emit(
      state.copyWith(
        themeState: state.themeState.withError(
          error: event.error,
        ),
      ),
    );
  }

  Future<void> _onRetryThemeSync(
    RetryThemeSyncEvent event,
    Emitter<AppThemeState> emit,
  ) async {
    final theme = _failedTheme;
    if (theme == null) return;
    await _syncTheme(ChangeThemeEvent(theme, shouldSync: true), emit);
  }

  Future<void> _syncTheme(
    ChangeThemeEvent event,
    Emitter<AppThemeState> emit,
  ) async {
    final persisted = event.theme.copyWith(id: kThemeId);
    try {
      await _themeRepository.setTheme(persisted);
      _failedTheme = null;

      emit(state.withTheme(data: persisted));
    } catch (error, stack) {
      _failedTheme = event.theme;
      add(ErrorEvent(mapException(error, stack)));
    }
  }
}

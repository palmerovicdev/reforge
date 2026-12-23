import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/app/theme/domain/use_cases/update_theme_use_case.dart';
import 'package:reforge/app/theme/domain/use_cases/watch_theme_use_case.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_event.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_state.dart';
import 'package:reforge/core/utils/error/exceptions/exception_mapper.dart';

@singleton
class AppThemeBloc extends Bloc<AppThemeEvent, AppThemeState> {
  new(
    this._watchThemeUseCase,
    this._updateThemeUseCase,
  ) : super(const AppThemeState()) {
    _themeSubscription = _watchThemeUseCase.call().listen(
      (theme) => add(SyncThemeEvent(theme)),
      onError: (Object error, StackTrace stack) =>
          add(ErrorEvent(mapException(error, stack))),
    );

    on<ChangeThemeEvent>(
      _onChangeTheme,
      transformer: sequential(),
    );

    on<SyncThemeEvent>(
      _onSyncTheme,
      transformer: sequential(),
    );

    on<RetryThemeSyncEvent>(
      _onRetryThemeSync,
      transformer: sequential(),
    );

    on<ErrorEvent>(
      _onError,
      transformer: sequential(),
    );

    on<RevertThemeEvent>(
      _onRevertTheme,
      transformer: sequential(),
    );
  }

  final WatchThemeUseCase _watchThemeUseCase;
  final UpdateThemeUseCase _updateThemeUseCase;

  late final StreamSubscription<ThemeEntity?> _themeSubscription;

  bool get canRetryLastSync => state.themeState.hasDraft;

  @override
  Future<void> close() async {
    await _themeSubscription.cancel();
    await super.close();
  }

  Future<void> _onRevertTheme(
    RevertThemeEvent event,
    Emitter<AppThemeState> emit,
  ) async {
    emit(
      state.copyWith(
        themeState: state.themeState.withoutDraft(),
      ),
    );
  }

  Future<void> _onChangeTheme(
    ChangeThemeEvent event,
    Emitter<AppThemeState> emit,
  ) async {
    if (!event.shouldSync) {
      return emit(
        state.copyWith(
          themeState: state.themeState.withDraft(
            data: event.theme,
          ),
        ),
      );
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
    final theme = state.themeState.draft;

    if (theme == null) return;

    await _syncTheme(ChangeThemeEvent(theme, shouldSync: true), emit);
  }

  Future<void> _syncTheme(
    ChangeThemeEvent event,
    Emitter<AppThemeState> emit,
  ) async {

    if (emit.isDone) return;

    final persisted = event.theme;

    emit(
      state.copyWith(
        themeState: state.themeState.withDraft(data: persisted),
      ),
    );

    try {
      await _updateThemeUseCase(persisted);
    } catch (error, stack) {

      if (emit.isDone) return;

      add(ErrorEvent(mapException(error, stack)));
    }
  }

  Future<void> _onSyncTheme(
    SyncThemeEvent event,
    Emitter<AppThemeState> emit,
  ) async {
    emit(
      state.copyWith(
        themeState: state.themeState.withData(data: event.theme),
      ),
    );
  }
}

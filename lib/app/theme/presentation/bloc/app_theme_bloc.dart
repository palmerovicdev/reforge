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
  final WatchThemeUseCase _watchThemeUseCase;
  final UpdateThemeUseCase _updateThemeUseCase;

  late final StreamSubscription<ThemeEntity?> _themeSubscription;

  new(
    this._watchThemeUseCase,
    this._updateThemeUseCase,
  ) : super(AppThemeState()) {
    _themeSubscription = _watchThemeUseCase.call().listen(
      (theme) => add(SyncThemeEvent(theme)),
      onError: (Object error, StackTrace stack) =>
          add(ErrorEvent(mapException(error, stack))),
    );

    on<ChangeThemeEvent>(
      (event, emit) => _onChangeTheme(event, emit),
      transformer: sequential(),
    );

    on<SyncThemeEvent>(
      (event, emit) => _onSyncTheme(event, emit),
      transformer: sequential(),
    );

    on<RetryThemeSyncEvent>(
      (event, emit) => _onRetryThemeSync(event, emit),
      transformer: sequential(),
    );

    on<ErrorEvent>(
      (event, emit) => _onError(event, emit),
      transformer: sequential(),
    );

    on<RevertThemeEvent>(
      (event, emit) => _onRevertTheme(event, emit),
      transformer: sequential(),
    );
  }

  bool get canRetryLastSync => state.themeState.hasDraft;

  @override
  Future<void> close() async {
    await _themeSubscription.cancel();
    await super.close();
  }

  void _onRevertTheme(
    RevertThemeEvent event,
    Emitter<AppThemeState> emit,
  ) async {
    emit(
      state.copyWith(
        themeState: state.themeState.withoutDraft(),
      ),
    );
  }

  void _onChangeTheme(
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

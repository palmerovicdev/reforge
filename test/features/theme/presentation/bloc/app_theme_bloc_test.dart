import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/app/theme/domain/repositories/theme_repository.dart';
import 'package:reforge/app/theme/domain/use_cases/update_theme_use_case.dart';
import 'package:reforge/app/theme/domain/use_cases/watch_theme_use_case.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_bloc.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_event.dart';
import 'package:reforge/core/utils/error/error_tag.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';
import 'package:sqlite3/sqlite3.dart';

class _FakeThemeRepository implements ThemeRepository {
  final controller = StreamController<ThemeEntity>.broadcast();
  final writes = <ThemeEntity>[];
  int failuresLeft = 0;

  @override
  Stream<ThemeEntity> watchTheme() => controller.stream;

  @override
  Future<int> setTheme(ThemeEntity theme) async {
    if (failuresLeft > 0) {
      failuresLeft--;
      throw SqliteException(
        extendedResultCode: 13,
        message: 'database or disk is full',
      );
    }
    writes.add(theme);
    controller.add(theme);
    return 1;
  }
}

void main() {
  late _FakeThemeRepository repository;
  late AppThemeBloc bloc;

  setUp(() {
    repository = _FakeThemeRepository();
    bloc = AppThemeBloc(
      WatchThemeUseCase(repository),
      UpdateThemeUseCase(repository),
    );
  });

  tearDown(() async {
    await bloc.close();
    await repository.controller.close();
  });

  test('a failing write produces a typed error state', () async {
    repository.failuresLeft = 1;
    final errorState = bloc.stream.firstWhere(
      (state) => state.themeState.error != null,
    );

    bloc.add(ChangeThemeEvent(const ThemeEntity(), shouldSync: true));
    final state = await errorState;

    expect(state.themeState.error, isA<DatabaseException>());
    expect(state.themeState.error!.code, 1005);
    expect(state.themeState.error!.tag, ErrorTag.dbDiskFull);
    expect(state.themeState.error!.cause, isA<SqliteException>());
    expect(bloc.canRetryLastSync, isTrue);
    expect(repository.writes, isEmpty);
  });

  test('a successful retry writes the theme and clears the error', () async {
    repository.failuresLeft = 1;
    final errorState = bloc.stream.firstWhere(
      (state) => state.themeState.error != null,
    );
    bloc.add(ChangeThemeEvent(const ThemeEntity(), shouldSync: true));
    await errorState;

    final recovered = bloc.stream.firstWhere(
      (state) => state.themeState.error == null,
    );
    bloc.add(RetryThemeSyncEvent());
    final state = await recovered;
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(state.themeState.error, isNull);
    expect(state.themeState.draft, isNotNull);
    expect(repository.writes, hasLength(1));
    expect(bloc.state.themeState.error, isNull);
    expect(bloc.canRetryLastSync, isFalse);
  });

  test('a local theme change never writes nor reports an error', () async {
    const previewed = ThemeEntity();
    final state = bloc.stream.firstWhere(
      (state) => state.themeState.draft == previewed,
    );

    bloc.add(ChangeThemeEvent(previewed));
    await state;

    expect(repository.writes, isEmpty);
    expect(bloc.state.themeState.error, isNull);
    expect(bloc.state.themeState.draftOrData, previewed);
  });

  test('retrying with nothing pending is a no-op', () async {
    bloc.add(RetryThemeSyncEvent());
    await Future<void>.delayed(Duration.zero);

    expect(repository.writes, isEmpty);
    expect(bloc.state.themeState.error, isNull);
  });
}

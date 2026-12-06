// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:reforge/core/database/app_database.dart' as _i195;
import 'package:reforge/features/theme/application/use_cases/get_theme_use_case.dart'
    as _i726;
import 'package:reforge/features/theme/application/use_cases/update_theme_use_case.dart'
    as _i845;
import 'package:reforge/features/theme/domain/repository/theme_repository.dart'
    as _i303;
import 'package:reforge/features/theme/infrastructure/repositories/theme_repository_impl.dart'
    as _i588;
import 'package:reforge/features/theme/presentation/cubit/theme_cubit.dart'
    as _i803;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.singleton<_i195.AppDatabase>(() => _i195.AppDatabase());
    gh.singleton<_i845.UpdateThemeUseCase>(
      () => _i845.UpdateThemeUseCase(gh<_i588.ThemeRepositoryImpl>()),
    );
    gh.singleton<_i726.GetThemeUseCase>(
      () => _i726.GetThemeUseCase(gh<_i588.ThemeRepositoryImpl>()),
    );
    gh.singleton<_i303.ThemeRepository>(
      () => _i588.ThemeRepositoryImpl(gh<_i195.AppDatabase>()),
    );
    gh.singleton<_i803.ThemeCubit>(
      () => _i803.ThemeCubit(
        gh<_i726.GetThemeUseCase>(),
        gh<_i845.UpdateThemeUseCase>(),
      ),
    );
    return this;
  }
}

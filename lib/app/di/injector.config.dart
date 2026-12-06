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
import 'package:reforge/features/theme/domain/repository/theme_repository.dart'
    as _i303;
import 'package:reforge/features/theme/infrastructure/repositories/theme_repository_impl.dart'
    as _i588;
import 'package:reforge/features/theme/presentation/cubit/app_theme_cubit.dart'
    as _i285;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.singleton<_i195.AppDatabase>(() => _i195.AppDatabase());
    gh.singleton<_i303.ThemeRepository>(
      () => _i588.ThemeRepositoryImpl(gh<_i195.AppDatabase>()),
    );
    gh.singleton<_i285.AppThemeCubit>(
      () => _i285.AppThemeCubit(gh<_i303.ThemeRepository>()),
    );
    return this;
  }
}

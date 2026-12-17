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
import 'package:reforge/app/theme/data/repositories/theme_repository_impl.dart'
    as _i647;
import 'package:reforge/app/theme/domain/repository/theme_repository.dart'
    as _i1056;
import 'package:reforge/app/theme/presentation/bloc/app_theme_bloc.dart'
    as _i637;
import 'package:reforge/core/database/app_database.dart' as _i195;
import 'package:reforge/core/utils/diagnostics/application/diagnostics_service.dart'
    as _i641;
import 'package:reforge/core/utils/diagnostics/diagnostics.dart' as _i483;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.singleton<_i195.AppDatabase>(() => _i195.AppDatabase());
    gh.singleton<_i641.DiagnosticsService>(() => _i641.DiagnosticsService());
    gh.singleton<_i483.Diagnostics>(() => _i483.Diagnostics());
    gh.singleton<_i1056.ThemeRepository>(
      () => _i647.ThemeRepositoryImpl(db: gh<_i195.AppDatabase>()),
    );
    gh.singleton<_i637.AppThemeBloc>(
      () => _i637.AppThemeBloc(gh<_i1056.ThemeRepository>()),
    );
    return this;
  }
}

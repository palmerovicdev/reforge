import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/app/theme/domain/repositories/theme_repository.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/core/utils/constants/theme.dart';

@Singleton(as: ThemeRepository)
class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl({
    required AppDatabase db,
  }) : _db = db;

  final AppDatabase _db;

  @override
  Stream<ThemeEntity> watchTheme() {
    return (_db.select(
      _db.themeTable,
    )..limit(1)).watchSingle();
  }

  @override
  Future<int> setTheme(ThemeEntity theme) {
    return _db
        .into(
          _db.themeTable,
        )
        .insertOnConflictUpdate(
          ThemeTableCompanion.insert(
            themeMode: theme.themeMode,
            scheme: theme.scheme,
            flexSchemeVisualDensity: theme.flexSchemeVisualDensity,
            trueBlack: theme.trueBlack,
            denseTextFields: theme.denseTextFields,
            id: Value(kThemeId),
          ),
        );
  }
}

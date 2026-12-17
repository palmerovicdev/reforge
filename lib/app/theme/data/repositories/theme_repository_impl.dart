import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:reforge/app/theme/domain/model/theme_model.dart';
import 'package:reforge/app/theme/domain/repository/theme_repository.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/core/utils/constants/theme.dart';

@Singleton(as: ThemeRepository)
class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl({
    required AppDatabase db,
  }) : _db = db;

  final AppDatabase _db;

  @override
  Stream<ThemeModel> watchTheme() {
    return (_db.select(
      _db.themeEntity,
    )..limit(1)).watchSingle();
  }

  @override
  Future<int> setTheme(ThemeModel theme) {
    return _db
        .into(
          _db.themeEntity,
        )
        .insertOnConflictUpdate(
          ThemeEntityCompanion.insert(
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

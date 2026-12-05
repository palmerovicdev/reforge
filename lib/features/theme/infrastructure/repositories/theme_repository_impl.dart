import 'package:injectable/injectable.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/features/theme/domain/repository/theme_repository.dart';

@singleton
class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<ThemeEntityData?> getTheme() {
    return (_db.select(
      _db.themeEntity,
    )).getSingleOrNull();
  }

  @override
  Future<int> setTheme(ThemeEntityData theme) {
    return _db.into(_db.themeEntity).insertOnConflictUpdate(theme);
  }
}

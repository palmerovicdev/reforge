import 'package:reforge/core/database/app_database.dart';

abstract class ThemeRepository {
  Future<ThemeEntityData?> getTheme();
  Future<int> setTheme(ThemeEntityData theme);
}


import 'package:injectable/injectable.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/features/theme/infrastructure/repositories/theme_repository_impl.dart';

@singleton
class UpdateThemeUseCase {

  final ThemeRepositoryImpl _themeRepositoryImpl;

  UpdateThemeUseCase(this._themeRepositoryImpl);

  void call(ThemeEntityData theme) async {
    final response = await _themeRepositoryImpl.setTheme(theme);

  }

}
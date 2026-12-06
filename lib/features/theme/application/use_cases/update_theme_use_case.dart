
import 'package:injectable/injectable.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';
import 'package:reforge/features/theme/infrastructure/repositories/theme_repository_impl.dart';

@singleton
class UpdateThemeUseCase {

  final ThemeRepositoryImpl _themeRepositoryImpl;

  UpdateThemeUseCase(this._themeRepositoryImpl);

  Future<void> call(ThemeModel theme) async {
    await _themeRepositoryImpl.setTheme(theme);
  }
}
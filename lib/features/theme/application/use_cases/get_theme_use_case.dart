import 'package:injectable/injectable.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/features/theme/infrastructure/repositories/theme_repository_impl.dart';

@singleton
class GetThemeUseCase {
  final ThemeRepositoryImpl _themeRepository;

  GetThemeUseCase(this._themeRepository);

  Future<ThemeEntityData?> call() {
    return _themeRepository.getTheme();
  }
}

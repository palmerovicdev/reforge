import 'package:injectable/injectable.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';
import 'package:reforge/features/theme/infrastructure/repositories/theme_repository_impl.dart';

@singleton
class GetThemeUseCase {
  final ThemeRepositoryImpl _themeRepository;

  GetThemeUseCase(this._themeRepository);

  Future<ThemeModel?> call() {
    return _themeRepository.getTheme();
  }
}

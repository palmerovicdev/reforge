import 'package:injectable/injectable.dart';
import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/app/theme/domain/repositories/theme_repository.dart';

@singleton
class UpdateThemeUseCase {
  final ThemeRepository repository;

  UpdateThemeUseCase(this.repository);

  Future<int> call(ThemeEntity theme) => repository.setTheme(theme);
}

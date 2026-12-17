import 'package:injectable/injectable.dart';
import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/app/theme/domain/repositories/theme_repository.dart';

@singleton
class WatchThemeUseCase {
  final ThemeRepository repository;

  WatchThemeUseCase(this.repository);

  Stream<ThemeEntity> call() => repository.watchTheme();
}

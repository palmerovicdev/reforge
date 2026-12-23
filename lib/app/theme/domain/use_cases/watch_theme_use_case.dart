import 'package:injectable/injectable.dart';
import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/app/theme/domain/repositories/theme_repository.dart';

@singleton
class WatchThemeUseCase {
  new(this.repository);

  final ThemeRepository repository;

  Stream<ThemeEntity> call() => repository.watchTheme();
}

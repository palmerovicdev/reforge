import 'package:reforge/app/theme/domain/entities/theme.dart';

abstract class ThemeRepository {
  Stream<ThemeEntity> watchTheme();
  Future<int> setTheme(ThemeEntity theme);
}

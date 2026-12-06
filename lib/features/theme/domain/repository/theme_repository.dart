import 'package:reforge/features/theme/domain/model/theme_model.dart';

abstract class ThemeRepository {
  Future<ThemeModel?> getTheme();
  Future<int> setTheme(ThemeModel theme);
}

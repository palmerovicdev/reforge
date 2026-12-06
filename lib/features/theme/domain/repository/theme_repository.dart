import 'package:reforge/features/theme/domain/model/theme_model.dart';

abstract class ThemeRepository {
  Stream<ThemeModel> watchTheme();
  Future<int> setTheme(ThemeModel theme);
}

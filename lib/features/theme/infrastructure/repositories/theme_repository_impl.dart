import 'package:injectable/injectable.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/features/theme/domain/repository/theme_repository.dart';

@Singleton(dependsOn: [AppDatabase])
class ThemeRepositoryImpl extends ThemeRepository {

}


import 'package:drift/drift.dart';
import 'package:reforge/app/theme/domain/model/theme_model.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/core/utils/constants/theme.dart';

extension OnCreateMigration on AppDatabase {
  OnCreate get schemaCreate => (m) async {
    await m.createAll();
    await into(themeEntity).insert(
      ThemeEntityCompanion.insert(
        id: Value(kThemeId),
        themeMode: kThemeMode,
        scheme: kThemeScheme,
        flexSchemeVisualDensity: VisualDensityType.fromDensity(
          kThemeVisualDensity,
        ),
        trueBlack: kThemeTrueBlack,
        denseTextFields: kThemeDenseTextFields,
      ),
    );
  };
}


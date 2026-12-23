
import 'package:drift/drift.dart';
import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/core/database/app_database.dart';
import 'package:reforge/core/utils/constants/theme.dart';

extension OnCreateMigration on AppDatabase {
  OnCreate get schemaCreate => (m) async {
    await m.createAll();
    await into(themeTable).insert(
      ThemeTableCompanion.insert(
        id: const Value(kThemeId),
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

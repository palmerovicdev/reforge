
import 'package:drift/drift.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart' hide Table;
import 'package:reforge/core/constants/theme.dart';
import 'package:reforge/core/database/connection.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';
import 'package:reforge/features/theme/infrastructure/tables/theme_table.dart';

part 'app_database.g.dart';

@singleton
@DriftDatabase(tables: [ThemeEntity])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  @override
  int get schemaVersion => 1;


  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(themeEntity).insert(
        ThemeEntityCompanion.insert(
          id: Value(kThemeId),
          themeMode: kThemeMode,
          scheme: kThemeScheme,
          flexSchemeVisualDensity: VisualDensityType.fromDensity(kThemeVisualDensity),
          trueBlack: kThemeTrueBlack,
          denseTextFields: kThemeDenseTextFields,
        ),
      );
    },
  );

}
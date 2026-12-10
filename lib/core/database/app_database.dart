import 'package:drift/drift.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart' hide Table;
import 'package:reforge/app/theme/domain/model/theme_model.dart';
import 'package:reforge/app/theme/infrastructure/tables/theme_table.dart';
import 'package:reforge/core/database/connection.dart';
import 'package:reforge/core/database/migrations/on_create.dart';
import 'package:reforge/core/database/migrations/on_upgrade.dart';

part 'app_database.g.dart';

@singleton
@DriftDatabase(tables: [ThemeEntity])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: schemaUpgrade,
    onCreate: schemaCreate,
  );
}


import 'package:drift/drift.dart';
import 'package:reforge/core/database/connection.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';
import 'package:reforge/features/theme/infrastructure/tables/theme_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [ThemeTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  @override
  int get schemaVersion => 1;

}
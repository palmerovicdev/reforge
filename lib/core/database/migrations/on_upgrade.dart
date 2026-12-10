
import 'package:drift/drift.dart';
import 'package:reforge/core/database/app_database.dart';

extension OnUpgradeMigration on AppDatabase {
  OnUpgrade get schemaUpgrade => (m, from, to) async {};
}

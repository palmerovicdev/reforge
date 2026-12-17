import 'package:drift/drift.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart' hide Table, Column;
import 'package:reforge/app/theme/domain/model/theme_model.dart';

@UseRowClass(ThemeModel)
class ThemeEntity extends Table {
  IntColumn get id => integer()();

  TextColumn get themeMode => textEnum<ThemeMode>()();

  TextColumn get scheme => textEnum<FlexScheme>()();

  TextColumn get flexSchemeVisualDensity => textEnum<VisualDensityType>()();

  BoolColumn get trueBlack => boolean()();

  BoolColumn get denseTextFields => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

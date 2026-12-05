
import 'package:drift/drift.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';

@UseRowClass(ThemeModel)
class ThemeTable extends Table {

  TextColumn get id => text()();
  TextColumn get themeMode => text()();
  TextColumn get scheme => text()();
  TextColumn get flexSchemeVisualDensity => textEnum<VisualDensityType>()();
  BoolColumn get trueBlack => boolean()();
  BoolColumn get denseTextFields => boolean()();

  @override
    Set<Column>? get primaryKey => {id};
}
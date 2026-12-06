import 'package:drift/drift.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart' hide Table, Column;
import 'package:reforge/features/theme/domain/model/theme_model.dart';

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

enum VisualDensityType {
  standard(VisualDensity.standard),
  compact(VisualDensity.compact),
  comfortable(VisualDensity.comfortable),
  spacious(
    VisualDensity(
      horizontal: VisualDensity.maximumDensity,
      vertical: VisualDensity.minimumDensity,
    ),
  ),
  system(VisualDensity.standard);

  final VisualDensity density;

  const VisualDensityType(this.density);

  static VisualDensityType fromDensity(VisualDensity density) =>
      VisualDensityType.values.firstWhere(
        (element) => element.density == density,
        orElse: () => VisualDensityType.system,
      );
}

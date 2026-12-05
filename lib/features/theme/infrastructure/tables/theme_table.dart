import 'package:drift/drift.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart' hide Table;

class ThemeTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get themeMode => textEnum<ThemeMode>()();

  TextColumn get scheme => textEnum<FlexScheme>()();

  TextColumn get flexSchemeVisualDensity => textEnum<VisualDensityType>()();

  BoolColumn get trueBlack => boolean()();

  BoolColumn get denseTextFields => boolean()();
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

  VisualDensityType fromDensity(VisualDensity density) =>
      VisualDensityType.values.firstWhere(
        (element) => element.density == density,
        orElse: () => VisualDensityType.system,
      );
}

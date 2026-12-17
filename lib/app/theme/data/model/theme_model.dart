import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:drift/drift.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:reforge/app/theme/domain/entities/theme.dart';

@UseRowClass(ThemeModel)
class ThemeTable extends Table {
  IntColumn get id => integer()();

  TextColumn get themeMode => textEnum<ThemeMode>()();

  TextColumn get scheme => textEnum<FlexScheme>()();

  TextColumn get flexSchemeVisualDensity => textEnum<VisualDensityType>()();

  BoolColumn get trueBlack => boolean()();

  BoolColumn get denseTextFields => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@serialize
@overrideEquality
class ThemeModel extends ThemeEntity {
  @redact
  final int id;

  const new({
    super.themeMode,
    super.scheme,
    super.flexSchemeVisualDensity,
    super.trueBlack,
    super.denseTextFields,
    required this.id,
  });

  Map<String, dynamic> toMap() => {
    'themeMode': themeMode.name,
    'scheme': scheme.name,
    'flexSchemeVisualDensity': flexSchemeVisualDensity.name,
    'trueBlack': trueBlack,
    'denseTextFields': denseTextFields,
    'id': id,
  };

  @override
  int get hashCode => Object.hash(
    themeMode,
    scheme,
    flexSchemeVisualDensity,
    trueBlack,
    denseTextFields,
    id,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ThemeModel &&
        other.themeMode == themeMode &&
        other.scheme == scheme &&
        other.flexSchemeVisualDensity == flexSchemeVisualDensity &&
        other.trueBlack == trueBlack &&
        other.denseTextFields == denseTextFields &&
        other.id == id;
  }
}

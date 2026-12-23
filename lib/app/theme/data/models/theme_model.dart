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
class ThemeModel extends ThemeEntity {
  const new({
    super.themeMode,
    super.scheme,
    super.flexSchemeVisualDensity,
    super.trueBlack,
    super.denseTextFields,
    required this.id,
  });

  @redact
  final int id;

  Map<String, dynamic> toMap() => {
    'themeMode': themeMode.name,
    'scheme': scheme.name,
    'flexSchemeVisualDensity': flexSchemeVisualDensity.name,
    'trueBlack': trueBlack,
    'denseTextFields': denseTextFields,
    'id': id,
  };

  @override
  List<Object?> get props => [...super.props, id];
}

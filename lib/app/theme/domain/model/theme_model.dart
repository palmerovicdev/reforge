import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/theme/infrastructure/tables/theme_table.dart';
import 'package:reforge/core/utils/constants/theme.dart';

@copyWith
@serialize
@overrideEquality
final class ThemeModel {
  final ThemeMode themeMode;
  final FlexScheme scheme;
  final VisualDensityType flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;
  @redact
  final int id;

  const ThemeModel({
    this.themeMode = kThemeMode,
    this.scheme = kThemeScheme,
    this.flexSchemeVisualDensity = VisualDensityType.system,
    this.trueBlack = kThemeTrueBlack,
    this.denseTextFields = kThemeDenseTextFields,
    this.id = kThemeId,
  });

  ThemeModel copyWith({
    ThemeMode? themeMode,
    FlexScheme? scheme,
    VisualDensityType? flexSchemeVisualDensity,
    bool? trueBlack,
    bool? denseTextFields,
    int? id,
  }) => ThemeModel(
    themeMode: themeMode ?? this.themeMode,
    scheme: scheme ?? this.scheme,
    flexSchemeVisualDensity:
        flexSchemeVisualDensity ?? this.flexSchemeVisualDensity,
    trueBlack: trueBlack ?? this.trueBlack,
    denseTextFields: denseTextFields ?? this.denseTextFields,
    id: id ?? this.id,
  );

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

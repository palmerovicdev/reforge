import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/core/constants/theme.dart';
import 'package:reforge/features/theme/infrastructure/tables/theme_table.dart';

@copyWith
final class ThemeModel extends Equatable {
  final ThemeMode themeMode;
  final FlexScheme scheme;
  final VisualDensityType flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;
  final int id;

  const ThemeModel({
    this.themeMode = kThemeMode,
    this.scheme = kThemeScheme,
    this.flexSchemeVisualDensity = VisualDensityType.system,
    this.trueBlack = kThemeTrueBlack,
    this.denseTextFields = kThemeDenseTextFields,
    this.id = 1,
  });

  @override
  List<Object?> get props => [
    themeMode,
    scheme,
    flexSchemeVisualDensity,
    trueBlack,
    denseTextFields,
  ];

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
}

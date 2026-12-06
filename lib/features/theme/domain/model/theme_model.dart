import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/features/theme/infrastructure/tables/theme_table.dart';

final class ThemeModel {
  final ThemeMode themeMode;
  final FlexScheme scheme;
  final VisualDensityType flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;
  final int id;

  const ThemeModel({
    required this.themeMode,
    required this.scheme,
    required this.flexSchemeVisualDensity,
    required this.trueBlack,
    required this.denseTextFields,
    this.id = 1,
  });
}
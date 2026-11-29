import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'gen/theme_model.freezed.dart';

@freezed
abstract class ThemeModel with _$ThemeModel {
  const factory ThemeModel({
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(FlexScheme.blackWhite) FlexScheme scheme,
    @Default(VisualDensityType.standard)
    VisualDensityType flexSchemeVisualDensity,
    @Default(false) bool trueBlack,
    @Default(true) bool denseTextFields,
  }) = _ThemeModel;
}

enum VisualDensityType {
  standard,
  compact,
  comfortable,
}
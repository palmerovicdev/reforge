import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'gen/theme_state.freezed.dart';

@freezed
abstract class ThemeState with _$ThemeState {
  const factory ThemeState({
    @Default(ThemeMode.dark) ThemeMode themeMode,
    @Default(FlexScheme.blackWhite) FlexScheme scheme,
    @Default(VisualDensity.standard) VisualDensity flexSchemeVisualDensity,
    @Default(false) bool trueBlack,
    @Default(true) bool denseTextFields,
  }) = _ThemeState;

  const ThemeState._();
}

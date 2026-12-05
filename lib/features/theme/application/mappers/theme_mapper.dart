import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/core/constants/theme.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';
import 'package:reforge/features/theme/presentation/cubit/theme_state.dart';

ThemeModel fromThemeState(ThemeState state) {
  return ThemeModel(
    id: kThemeId,
    themeMode: state.themeMode.name,
    scheme: state.scheme.name,
    flexSchemeVisualDensity: switch (state.flexSchemeVisualDensity) {
      VisualDensity.standard => VisualDensityType.standard,
      VisualDensity.compact => VisualDensityType.compact,
      VisualDensity.comfortable => VisualDensityType.comfortable,
      _ => throw ArgumentError.value(
        state.flexSchemeVisualDensity,
        'flexSchemeVisualDensity',
        'Unsupported visual density',
      ),
    },
    trueBlack: state.trueBlack,
    denseTextFields: state.denseTextFields,
  );
}

ThemeState toThemeState(ThemeModel model) {
  return ThemeState(
    themeMode: ThemeMode.values.firstWhere(
      (value) => value.name == model.themeMode,
      orElse: () => ThemeMode.system,
    ),
    scheme: FlexScheme.values.firstWhere(
      (value) => value.name == model.scheme,
      orElse: () => FlexScheme.blackWhite,
    ),
    flexSchemeVisualDensity: switch (model.flexSchemeVisualDensity) {
      VisualDensityType.standard => VisualDensity.standard,
      VisualDensityType.compact => VisualDensity.compact,
      VisualDensityType.comfortable => VisualDensity.comfortable,
    },
    trueBlack: model.trueBlack,
    denseTextFields: model.denseTextFields,
  );
}

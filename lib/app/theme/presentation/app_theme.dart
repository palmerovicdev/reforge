import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/theme/domain/model/theme_model.dart';

ThemeData light(ThemeModel theme) {
  return FlexThemeData.light(
    scheme: theme.scheme,
    subThemesData: FlexSubThemesData(
      interactionEffects: true,
      tintedDisabledControls: true,
      useM2StyleDividerInM3: true,
      defaultRadius: 4.0,
      inputDecoratorRadius: 8.0,
      searchBarRadius: 8.0,
      searchViewRadius: 8.0,
      inputDecoratorBorderType: FlexInputBorderType.outline,
      inputDecoratorIsDense: theme.denseTextFields,
      alignedDropdown: true,
      navigationRailUseIndicator: true,
    ),
    visualDensity: theme.flexSchemeVisualDensity.density,
  );
}

ThemeData dark(ThemeModel theme) {
  return FlexThemeData.dark(
    scheme: theme.scheme,
    subThemesData: FlexSubThemesData(
      interactionEffects: true,
      tintedDisabledControls: true,
      blendOnColors: true,
      useM2StyleDividerInM3: true,
      defaultRadius: 4.0,
      inputDecoratorRadius: 8.0,
      searchBarRadius: 8.0,
      searchViewRadius: 8.0,
      inputDecoratorBorderType: FlexInputBorderType.outline,
      inputDecoratorIsDense: theme.denseTextFields,
      alignedDropdown: true,
      navigationRailUseIndicator: true,
    ),
    darkIsTrueBlack: theme.trueBlack,
    visualDensity: theme.flexSchemeVisualDensity.density,
  );
}
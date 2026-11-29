import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/shared/features/theme/domain/model/theme_model.dart';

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

  factory ThemeState.fromModel(ThemeModel model) => _ThemeState(
    themeMode: model.themeMode,
    scheme: model.scheme,
    flexSchemeVisualDensity: switch (model.flexSchemeVisualDensity) {
      VisualDensityType.standard => VisualDensity.standard,
      VisualDensityType.compact => VisualDensity.compact,
      VisualDensityType.comfortable => VisualDensity.comfortable,
    },
    trueBlack: model.trueBlack,
    denseTextFields: model.denseTextFields,
  );

  ThemeModel get model => ThemeModel(
    themeMode: themeMode,
    scheme: scheme,
    flexSchemeVisualDensity: switch (flexSchemeVisualDensity) {
      VisualDensity.standard => VisualDensityType.standard,
      VisualDensity.compact => VisualDensityType.compact,
      VisualDensity.comfortable => VisualDensityType.comfortable,
      _ => throw ArgumentError.value(
        flexSchemeVisualDensity,
        'flexSchemeVisualDensity',
        'Unsupported visual density',
      ),
    },
    trueBlack: trueBlack,
    denseTextFields: denseTextFields,
  );
}

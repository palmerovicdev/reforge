import 'package:equatable/equatable.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode, VisualDensity;
import 'package:reforge/core/utils/constants/theme.dart';

class ThemeEntity extends Equatable {
  final ThemeMode themeMode;
  final FlexScheme scheme;
  final VisualDensityType flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;

  const ThemeEntity({
    this.themeMode = kThemeMode,
    this.scheme = kThemeScheme,
    this.flexSchemeVisualDensity = VisualDensityType.system,
    this.trueBlack = kThemeTrueBlack,
    this.denseTextFields = kThemeDenseTextFields,
  });

  ThemeEntity copyWith({
    ThemeMode? themeMode,
    FlexScheme? scheme,
    VisualDensityType? flexSchemeVisualDensity,
    bool? trueBlack,
    bool? denseTextFields,
  }) => ThemeEntity(
    themeMode: themeMode ?? this.themeMode,
    scheme: scheme ?? this.scheme,
    flexSchemeVisualDensity:
        flexSchemeVisualDensity ?? this.flexSchemeVisualDensity,
    trueBlack: trueBlack ?? this.trueBlack,
    denseTextFields: denseTextFields ?? this.denseTextFields,
  );

  @override
  List<Object?> get props => [
    themeMode,
    scheme,
    flexSchemeVisualDensity,
    trueBlack,
    denseTextFields,
  ];
}

enum VisualDensityType {
  standard(VisualDensity.standard),
  compact(VisualDensity.compact),
  comfortable(VisualDensity.comfortable),
  spacious(
    VisualDensity(
      horizontal: VisualDensity.maximumDensity,
      vertical: VisualDensity.minimumDensity,
    ),
  ),
  system(VisualDensity.standard);

  final VisualDensity density;

  const VisualDensityType(this.density);

  static VisualDensityType fromDensity(VisualDensity density) =>
      VisualDensityType.values.firstWhere(
        (element) => element.density == density,
        orElse: () => VisualDensityType.system,
      );
}

import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/core/constants/theme.dart';

@CopyWith()
final class ThemeState with Equatable {
  const ThemeState({
    this.themeMode = kThemeMode,
    this.scheme = kThemeScheme,
    this.flexSchemeVisualDensity = kThemeVisualDensity,
    this.trueBlack = kThemeTrueBlack,
    this.denseTextFields = kThemeDenseTextFields,
  });

  final ThemeMode themeMode;
  final FlexScheme scheme;
  final VisualDensity flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;

  @override
  List<Object?> get props => [
    themeMode,
    scheme,
    flexSchemeVisualDensity,
    trueBlack,
    denseTextFields,
  ];

  ThemeState copyWith({
    ThemeMode? themeMode,
    FlexScheme? scheme,
    VisualDensity? flexSchemeVisualDensity,
    bool? trueBlack,
    bool? denseTextFields,
  }) => ThemeState(
    themeMode: themeMode ?? this.themeMode,
    scheme: scheme ?? this.scheme,
    flexSchemeVisualDensity:
        flexSchemeVisualDensity ?? this.flexSchemeVisualDensity,
    trueBlack: trueBlack ?? this.trueBlack,
    denseTextFields: denseTextFields ?? this.denseTextFields,
  );
}

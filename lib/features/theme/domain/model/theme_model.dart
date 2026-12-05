
import 'package:equatable/equatable.dart';
import 'package:reforge/core/constants/theme.dart';

final class ThemeModel extends Equatable {
  const ThemeModel({
    this.id = kThemeId,
    this.themeMode = 'system',
    this.scheme = 'blackWhite',
    this.flexSchemeVisualDensity = VisualDensityType.standard,
    this.trueBlack = false,
    this.denseTextFields = true,
  });

  final String id;
  final String themeMode;
  final String scheme;
  final VisualDensityType flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;

  @override
  List<Object?> get props => [
    id,
    themeMode,
    scheme,
    flexSchemeVisualDensity,
    trueBlack,
    denseTextFields,
  ];
}

enum VisualDensityType {
  standard,
  compact,
  comfortable,
}
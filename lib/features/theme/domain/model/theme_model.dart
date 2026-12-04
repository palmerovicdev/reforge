
final class ThemeModel {
  const ThemeModel({
    this.themeMode = 'system',
    this.scheme = 'blackWhite',
    this.flexSchemeVisualDensity = VisualDensityType.standard,
    this.trueBlack = false,
    this.denseTextFields = true,
  });

  final String themeMode;
  final String scheme;
  final VisualDensityType flexSchemeVisualDensity;
  final bool trueBlack;
  final bool denseTextFields;
}

enum VisualDensityType {
  standard,
  compact,
  comfortable,
}
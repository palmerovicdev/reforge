import 'package:freezed_annotation/freezed_annotation.dart';

part 'gen/theme_model.freezed.dart';

@freezed
abstract class ThemeModel with _$ThemeModel {
  const factory ThemeModel({
    @Default('system') String themeMode,
    @Default('blackWhite') String scheme,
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
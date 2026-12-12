import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:reforge/app/theme/domain/model/theme_model.dart';
import 'package:reforge/core/utils/generics/base_state.dart';

@copyWith
@overrideEquality
final class AppThemeState{
  const AppThemeState({
    this.themeState = const BaseState<ThemeModel>(
      data: ThemeModel(),
    ),
  });

  final BaseState<ThemeModel> themeState;

  AppThemeState withTheme({ThemeModel? data}) => AppThemeState(
    themeState: themeState.withData(data: data ?? themeState.data),
  );

  AppThemeState copyWith({BaseState<ThemeModel>? themeState}) =>
      AppThemeState(themeState: themeState ?? this.themeState);

  @override
  int get hashCode => themeState.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppThemeState && other.themeState == themeState;
  }

}

import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/core/utils/generics/base_state.dart';

@copyWith
@overrideEquality
final class AppThemeState{
  const AppThemeState({
    this.themeState = const BaseState<ThemeEntity>(
      data: ThemeEntity(),
    ),
  });

  final BaseState<ThemeEntity> themeState;

  AppThemeState withTheme({ThemeEntity? data}) => AppThemeState(
    themeState: themeState.withData(data: data ?? themeState.data),
  );

  AppThemeState copyWith({BaseState<ThemeEntity>? themeState}) =>
      AppThemeState(themeState: themeState ?? this.themeState);

  @override
  int get hashCode => themeState.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppThemeState && other.themeState == themeState;
  }

}

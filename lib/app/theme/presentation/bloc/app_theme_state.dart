import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:reforge/app/theme/domain/model/theme_model.dart';
import 'package:reforge/core/generics/base_default_state.dart';

@copyWith
final class AppThemeState with Equatable {
  const AppThemeState({
    this.themeState = const BaseDefaultState<ThemeModel>(defaultData: ThemeModel()),
  });

  final BaseDefaultState<ThemeModel> themeState;

  @override
  List<Object?> get props => [
    themeState,
  ];

  AppThemeState copyWith({BaseDefaultState<ThemeModel>? themeState}) =>
    AppThemeState(themeState: themeState ?? this.themeState);

  AppThemeState withTheme({ThemeModel? data}) =>
    AppThemeState(themeState: themeState.withData(data: data ?? themeState.dataLastOrDef));
}

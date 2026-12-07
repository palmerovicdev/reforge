import 'package:reforge/core/error/error_state.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';

abstract class AppThemeEvent {}

class ChangeThemeEvent extends AppThemeEvent {
  final ThemeModel theme;
  final bool shouldSync;

  ChangeThemeEvent(this.theme, {this.shouldSync = false});
}

class ErrorEvent extends AppThemeEvent {
  ErrorState error;

  ErrorEvent(this.error);
}
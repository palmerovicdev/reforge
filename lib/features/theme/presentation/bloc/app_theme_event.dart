import 'package:reforge/core/error/exceptions/app_exception.dart';
import 'package:reforge/features/theme/domain/model/theme_model.dart';

abstract class AppThemeEvent {}

class ChangeThemeEvent extends AppThemeEvent {
  final ThemeModel theme;
  final bool shouldSync;

  ChangeThemeEvent(this.theme, {this.shouldSync = false});
}

class RetryThemeSyncEvent extends AppThemeEvent {}

class ErrorEvent extends AppThemeEvent {
  AppException error;

  ErrorEvent(this.error);
}

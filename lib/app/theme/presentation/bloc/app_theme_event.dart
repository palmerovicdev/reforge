import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';

abstract class AppThemeEvent {}

class ChangeThemeEvent extends AppThemeEvent {
  final ThemeEntity theme;
  final bool shouldSync;

  ChangeThemeEvent(this.theme, {this.shouldSync = false});
}

class SyncThemeEvent extends AppThemeEvent {
  final ThemeEntity theme;
  SyncThemeEvent(this.theme);
}

class RevertThemeEvent extends AppThemeEvent {}

class RetryThemeSyncEvent extends AppThemeEvent {}

class ErrorEvent extends AppThemeEvent {
  AppException error;

  ErrorEvent(this.error);
}

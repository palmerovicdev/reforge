import 'package:reforge/app/theme/domain/model/theme_model.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';

abstract class AppThemeEvent {}

class ChangeThemeEvent extends AppThemeEvent {
  final ThemeModel theme;
  final bool shouldSync;

  ChangeThemeEvent(this.theme, {this.shouldSync = false});
}

class SyncThemeEvent extends AppThemeEvent {
  final ThemeModel theme;
  SyncThemeEvent(this.theme);
}

class RetryThemeSyncEvent extends AppThemeEvent {}

class ErrorEvent extends AppThemeEvent {
  AppException error;

  ErrorEvent(this.error);
}

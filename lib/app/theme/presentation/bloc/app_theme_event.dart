import 'package:reforge/app/theme/domain/entities/theme.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';

abstract class AppThemeEvent;

class ChangeThemeEvent extends AppThemeEvent {
  new(this.theme, {this.shouldSync = false});

  final ThemeEntity theme;
  final bool shouldSync;
}

class SyncThemeEvent extends AppThemeEvent {
  new(this.theme);
  final ThemeEntity theme;
}

class RevertThemeEvent extends AppThemeEvent;

class RetryThemeSyncEvent extends AppThemeEvent;

class ErrorEvent extends AppThemeEvent {
  new(this.error);

  AppException error;
}

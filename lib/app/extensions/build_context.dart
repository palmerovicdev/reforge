import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/l10n/app_localizations.dart';

extension L10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
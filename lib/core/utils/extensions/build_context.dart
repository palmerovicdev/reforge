import 'package:material_ui/material_ui.dart';
import 'package:reforge/core/l10n/app_localizations.dart';

extension L10n on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this)!;
}
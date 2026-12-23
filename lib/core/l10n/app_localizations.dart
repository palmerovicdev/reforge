import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:reforge/core/l10n/app_localizations_en.dart';
import 'package:reforge/core/l10n/app_localizations_es.dart';

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the
/// AppLocalizations.supportedLocales property.
abstract class AppLocalizations {
  new(String locale) : localeName = intl.Intl.canonicalizedLocale(locale);

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate
  /// along with GlobalMaterialLocalizations.delegate,
  /// GlobalCupertinoLocalizations.delegate, and
  /// GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static final List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @errorDbBusy.
  ///
  /// In en, this message translates to:
  /// **'The database is busy. Please try again.'**
  String get errorDbBusy;

  /// No description provided for @errorDbLocked.
  ///
  /// In en, this message translates to:
  /// **'The database is locked by another operation.'**
  String get errorDbLocked;

  /// No description provided for @errorDbReadOnly.
  ///
  /// In en, this message translates to:
  /// **'The database is read-only.'**
  String get errorDbReadOnly;

  /// No description provided for @errorDbCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The saved data is damaged.'**
  String get errorDbCorrupt;

  /// No description provided for @errorDbDiskFull.
  ///
  /// In en, this message translates to:
  /// **'There is no space left on the device.'**
  String get errorDbDiskFull;

  /// No description provided for @errorDbIo.
  ///
  /// In en, this message translates to:
  /// **'Could not read the device storage.'**
  String get errorDbIo;

  /// No description provided for @errorDbCantOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open the app database.'**
  String get errorDbCantOpen;

  /// No description provided for @errorDbNotADb.
  ///
  /// In en, this message translates to:
  /// **'The database file is not valid.'**
  String get errorDbNotADb;

  /// No description provided for @errorDbUnique.
  ///
  /// In en, this message translates to:
  /// **'This record already exists.'**
  String get errorDbUnique;

  /// No description provided for @errorDbNotNull.
  ///
  /// In en, this message translates to:
  /// **'A required field is missing.'**
  String get errorDbNotNull;

  /// No description provided for @errorDbForeignKey.
  ///
  /// In en, this message translates to:
  /// **'This record is linked to other data.'**
  String get errorDbForeignKey;

  /// No description provided for @errorDbConstraint.
  ///
  /// In en, this message translates to:
  /// **'The data does not meet the database rules.'**
  String get errorDbConstraint;

  /// No description provided for @errorDbInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Some values are not valid.'**
  String get errorDbInvalidData;

  /// No description provided for @errorDbRollback.
  ///
  /// In en, this message translates to:
  /// **'The change could not be undone.'**
  String get errorDbRollback;

  /// No description provided for @errorDbGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the database.'**
  String get errorDbGeneric;

  /// No description provided for @errorDbStateError.
  ///
  /// In en, this message translates to:
  /// **'The database operation failed.'**
  String get errorDbStateError;

  /// No description provided for @errorPlatformGeneric.
  ///
  /// In en, this message translates to:
  /// **'The system rejected the request.'**
  String get errorPlatformGeneric;

  /// No description provided for @errorPluginMissing.
  ///
  /// In en, this message translates to:
  /// **'This feature is not available on this device.'**
  String get errorPluginMissing;

  /// No description provided for @errorFramework.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on screen.'**
  String get errorFramework;

  /// No description provided for @errorNetworkUnreachable.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errorNetworkUnreachable;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long.'**
  String get errorTimeout;

  /// No description provided for @errorHttp.
  ///
  /// In en, this message translates to:
  /// **'The server returned an error.'**
  String get errorHttp;

  /// No description provided for @errorTls.
  ///
  /// In en, this message translates to:
  /// **'The connection is not secure.'**
  String get errorTls;

  /// No description provided for @errorFileSystem.
  ///
  /// In en, this message translates to:
  /// **'Could not access the file.'**
  String get errorFileSystem;

  /// No description provided for @errorFormat.
  ///
  /// In en, this message translates to:
  /// **'The data has an invalid format.'**
  String get errorFormat;

  /// No description provided for @errorJson.
  ///
  /// In en, this message translates to:
  /// **'The data could not be read.'**
  String get errorJson;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened.'**
  String get errorUnknown;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const new();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale'
    ' "$locale". This is likely an issue with the localizations '
    'generation tool. Please file an issue on GitHub with a reproducible'
    ' sample app and the gen-l10n configuration that was used.',
  );
}

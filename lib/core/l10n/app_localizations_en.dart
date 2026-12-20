// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get hello => 'Hello';

  @override
  String get errorDbBusy => 'The database is busy. Please try again.';

  @override
  String get errorDbLocked => 'The database is locked by another operation.';

  @override
  String get errorDbReadOnly => 'The database is read-only.';

  @override
  String get errorDbCorrupt => 'The saved data is damaged.';

  @override
  String get errorDbDiskFull => 'There is no space left on the device.';

  @override
  String get errorDbIo => 'Could not read the device storage.';

  @override
  String get errorDbCantOpen => 'Could not open the app database.';

  @override
  String get errorDbNotADb => 'The database file is not valid.';

  @override
  String get errorDbUnique => 'This record already exists.';

  @override
  String get errorDbNotNull => 'A required field is missing.';

  @override
  String get errorDbForeignKey => 'This record is linked to other data.';

  @override
  String get errorDbConstraint => 'The data does not meet the database rules.';

  @override
  String get errorDbInvalidData => 'Some values are not valid.';

  @override
  String get errorDbRollback => 'The change could not be undone.';

  @override
  String get errorDbGeneric => 'Something went wrong with the database.';

  @override
  String get errorDbStateError => 'The database operation failed.';

  @override
  String get errorPlatformGeneric => 'The system rejected the request.';

  @override
  String get errorPluginMissing =>
      'This feature is not available on this device.';

  @override
  String get errorFramework => 'Something went wrong on screen.';

  @override
  String get errorNetworkUnreachable => 'No internet connection.';

  @override
  String get errorTimeout => 'The request took too long.';

  @override
  String get errorHttp => 'The server returned an error.';

  @override
  String get errorTls => 'The connection is not secure.';

  @override
  String get errorFileSystem => 'Could not access the file.';

  @override
  String get errorFormat => 'The data has an invalid format.';

  @override
  String get errorJson => 'The data could not be read.';

  @override
  String get errorUnknown => 'Something unexpected happened.';

  @override
  String get retry => 'Retry';

  @override
  String get dismiss => 'Dismiss';
}

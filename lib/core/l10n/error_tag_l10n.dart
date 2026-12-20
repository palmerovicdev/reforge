import 'package:reforge/core/l10n/app_localizations.dart';
import 'package:reforge/core/utils/error/error_tag.dart';

/// Resolves an [ErrorTag] to its localized message.
///
/// Exhaustive on purpose: adding an [ErrorTag] value without a case here does
/// not compile, and adding a case whose arb key is missing does not compile
/// either.
extension ErrorTagL10n on AppLocalizations {
  String messageFor(ErrorTag tag) => switch (tag) {
    ErrorTag.dbBusy => errorDbBusy,
    ErrorTag.dbLocked => errorDbLocked,
    ErrorTag.dbReadOnly => errorDbReadOnly,
    ErrorTag.dbCorrupt => errorDbCorrupt,
    ErrorTag.dbDiskFull => errorDbDiskFull,
    ErrorTag.dbIo => errorDbIo,
    ErrorTag.dbCantOpen => errorDbCantOpen,
    ErrorTag.dbNotADb => errorDbNotADb,
    ErrorTag.dbUnique => errorDbUnique,
    ErrorTag.dbNotNull => errorDbNotNull,
    ErrorTag.dbForeignKey => errorDbForeignKey,
    ErrorTag.dbConstraint => errorDbConstraint,
    ErrorTag.dbInvalidData => errorDbInvalidData,
    ErrorTag.dbRollback => errorDbRollback,
    ErrorTag.dbGeneric => errorDbGeneric,
    ErrorTag.platformGeneric => errorPlatformGeneric,
    ErrorTag.pluginMissing => errorPluginMissing,
    ErrorTag.framework => errorFramework,
    ErrorTag.networkUnreachable => errorNetworkUnreachable,
    ErrorTag.timeout => errorTimeout,
    ErrorTag.http => errorHttp,
    ErrorTag.tls => errorTls,
    ErrorTag.fileSystem => errorFileSystem,
    ErrorTag.format => errorFormat,
    ErrorTag.json => errorJson,
    ErrorTag.unknown => errorUnknown,
    ErrorTag.dbStateError => errorDbStateError,
  };
}

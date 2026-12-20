/// - 1000-1999 database (Drift + SQLite)
/// - 2000-2999 platform channels (Flutter)
/// - 3000-3999 io / network
/// - 4000-4999 parsing
/// - 9000-9999 fallback
enum ErrorTag {
  // Database.
  dbBusy,
  dbLocked,
  dbReadOnly,
  dbCorrupt,
  dbDiskFull,
  dbIo,
  dbCantOpen,
  dbNotADb,
  dbUnique,
  dbNotNull,
  dbForeignKey,
  dbConstraint,
  dbInvalidData,
  dbRollback,
  dbGeneric,
  dbStateError,

  // Platform channels.
  platformGeneric,
  pluginMissing,
  framework,

  // Io and network.
  networkUnreachable,
  timeout,
  http,
  tls,
  fileSystem,

  // Parsing.
  format,
  json,

  // Fallback.
  unknown,
}

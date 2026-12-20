import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' as services;
import 'package:reforge/core/utils/error/error_tag.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';
import 'package:sqlite3/sqlite3.dart';

AppException mapException(Object error, [StackTrace? stack]) {
  if (error is AppException) return error;

  if (error is DriftWrappedException) {
    final cause = error.cause;
    if (cause != null && !identical(cause, error)) {
      return mapException(cause, error.trace ?? stack);
    }
    return DatabaseException(
      message: error.message,
      code: 1099,
      tag: ErrorTag.dbGeneric,
      cause: error,
      stackTrace: stack,
    );
  }

  if (error is SqliteException) return _fromSqlite(error, stack);

  if (error is InvalidDataException) {
    return DatabaseException(
      message: error.message,
      code: 1012,
      tag: ErrorTag.dbInvalidData,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is CouldNotRollBackException) {
    return DatabaseException(
      message: error.exception.toString(),
      code: 1013,
      tag: ErrorTag.dbRollback,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is StateError ) {
    return DatabaseException(
      message: error.toString(),
      code: 1014,
      tag: ErrorTag.dbStateError,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is services.PlatformException) {
    return PlatformChannelException(
      message: error.message,
      code: 2001,
      tag: ErrorTag.platformGeneric,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is services.MissingPluginException) {
    return PlatformChannelException(
      message: error.message,
      code: 2002,
      tag: ErrorTag.pluginMissing,
      cause: error,
      stackTrace: stack,
    );
  }

  if (error is TlsException) {
    return IoException(
      message: error.message,
      code: 3004,
      tag: ErrorTag.tls,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is SocketException) {
    return IoException(
      message: error.message,
      code: 3001,
      tag: ErrorTag.networkUnreachable,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is HttpException) {
    return IoException(
      message: error.message,
      code: 3003,
      tag: ErrorTag.http,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is FileSystemException) {
    return IoException(
      message: error.message,
      code: 3005,
      tag: ErrorTag.fileSystem,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is IOException) {
    return IoException(
      message: error.toString(),
      code: 3006,
      tag: ErrorTag.fileSystem,
      cause: error,
      stackTrace: stack,
    );
  }

  if (error is TimeoutException) {
    return IoException(
      message: error.message,
      code: 3002,
      tag: ErrorTag.timeout,
      cause: error,
      stackTrace: stack,
    );
  }

  if (error is JsonUnsupportedObjectError) {
    return ParseException(
      message: error.toString(),
      code: 4002,
      tag: ErrorTag.json,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is FormatException) {
    return ParseException(
      message: error.message,
      code: 4001,
      tag: ErrorTag.format,
      cause: error,
      stackTrace: stack,
    );
  }

  return UnknownException(
    cause: error,
    stackTrace: stack,
    message: error.toString(),
  );
}

DatabaseException _fromSqlite(SqliteException error, StackTrace? stack) {
  final (code, tag) = switch (error.extendedResultCode) {
    1555 || 2067 => (1008, ErrorTag.dbUnique), // PRIMARY KEY | UNIQUE
    1299 => (1009, ErrorTag.dbNotNull),
    787 => (1010, ErrorTag.dbForeignKey),
    275 => (1011, ErrorTag.dbConstraint), // CHECK
    _ => switch (error.resultCode) {
      5 => (1001, ErrorTag.dbBusy),
      6 => (1002, ErrorTag.dbLocked),
      8 => (1003, ErrorTag.dbReadOnly),
      10 => (1006, ErrorTag.dbIo),
      11 => (1004, ErrorTag.dbCorrupt),
      13 => (1005, ErrorTag.dbDiskFull),
      14 => (1007, ErrorTag.dbCantOpen),
      19 => (1011, ErrorTag.dbConstraint),
      26 => (1014, ErrorTag.dbNotADb),
      _ => (1099, ErrorTag.dbGeneric),
    },
  };

  return DatabaseException(
    message: error.message,
    code: code,
    tag: tag,
    cause: error,
    stackTrace: stack,
  );
}

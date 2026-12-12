import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reforge/core/utils/error/error_tag.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';
import 'package:reforge/core/utils/error/exceptions/exception_mapper.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final stack = StackTrace.current;

  group('mapException', () {
    test('returns the same instance when it is already an AppException', () {
      const original = UnknownException();

      expect(identical(mapException(original), original), isTrue);
    });

    test('never maps programmer Errors, they stay visible', () {
      final error = RangeError('bad');

      final result = mapException(error, stack);

      expect(result, isA<UnknownException>());
      expect(result.cause, same(error));
    });

    group('sqlite3', () {
      DatabaseException mapSqlite(int extended) {
        return mapException(
          SqliteException(extendedResultCode: extended, message: 'boom'),
          stack,
        ) as DatabaseException;
      }

      const cases = <int, (int, ErrorTag)>{
        2067: (1008, ErrorTag.dbUnique),
        1555: (1008, ErrorTag.dbUnique),
        1299: (1009, ErrorTag.dbNotNull),
        787: (1010, ErrorTag.dbForeignKey),
        275: (1011, ErrorTag.dbConstraint),
        5: (1001, ErrorTag.dbBusy),
        6: (1002, ErrorTag.dbLocked),
        8: (1003, ErrorTag.dbReadOnly),
        10: (1006, ErrorTag.dbIo),
        11: (1004, ErrorTag.dbCorrupt),
        13: (1005, ErrorTag.dbDiskFull),
        14: (1007, ErrorTag.dbCantOpen),
        19: (1011, ErrorTag.dbConstraint),
        26: (1014, ErrorTag.dbNotADb),
        999: (1099, ErrorTag.dbGeneric),
      };

      cases.forEach((extended, expected) {
        test('extended code $extended maps to ${expected.$2.name}', () {
          final result = mapSqlite(extended);

          expect(result.code, expected.$1);
          expect(result.tag, expected.$2);
          expect(result.message, 'boom');
          expect(result, isA<DatabaseException>());
        });
      });
    });

    group('drift', () {
      test('unwraps DriftWrappedException and keeps the real code', () {
        final wrapped = DriftWrappedException(
          message: 'bad statement',
          cause: SqliteException(
            extendedResultCode: 5,
            message: 'database is locked',
          ),
        );

        final result = mapException(wrapped, stack);

        expect(result.code, 1001);
        expect(result.tag, ErrorTag.dbBusy);
        expect(result, isA<DatabaseException>());
      });

      test('falls back to dbGeneric when the wrapper has no cause', () {
        final wrapped = DriftWrappedException(message: 'no cause');

        final result = mapException(wrapped, stack);

        expect(result.code, 1099);
        expect(result.tag, ErrorTag.dbGeneric);
        expect(result.cause, same(wrapped));
        expect(result.message, 'no cause');
      });

      test('does not loop when the wrapper wraps itself', () {
        final wrapped = DriftWrappedException(message: 'self');
        final cyclic = DriftWrappedException(message: 'cyclic', cause: wrapped);

        final result = mapException(cyclic, stack);

        expect(result.code, 1099);
        expect(result.tag, ErrorTag.dbGeneric);
      });

      test('maps InvalidDataException', () {
        final result = mapException(InvalidDataException('bad row'), stack);

        expect(result.code, 1012);
        expect(result.tag, ErrorTag.dbInvalidData);
      });

      test('maps CouldNotRollBackException', () {
        final result = mapException(
          CouldNotRollBackException(
            StateError('inner'),
            stack,
            StateError('rollback failed'),
          ),
          stack,
        );

        expect(result.code, 1013);
        expect(result.tag, ErrorTag.dbRollback);
        expect(result.message, contains('rollback failed'));
      });
    });

    group('platform channels', () {
      test('maps PlatformException to a generic platform code', () {
        final result = mapException(
          PlatformException(code: 'PERMISSION_DENIED', message: 'nope'),
          stack,
        );

        expect(result.code, 2001);
        expect(result.tag, ErrorTag.platformGeneric);
        expect(result.message, 'nope');
        expect(result, isA<PlatformChannelException>());
      });

      test('maps MissingPluginException', () {
        final result = mapException(MissingPluginException('no impl'), stack);

        expect(result.code, 2002);
        expect(result.tag, ErrorTag.pluginMissing);
      });
    });

    group('io and network', () {
      test('maps SocketException', () {
        final result = mapException(const SocketException('offline'), stack);

        expect(result.code, 3001);
        expect(result.tag, ErrorTag.networkUnreachable);
        expect(result.message, 'offline');
        expect(result, isA<IoException>());
      });

      test('maps TimeoutException', () {
        final result = mapException(TimeoutException('slow'), stack);

        expect(result.code, 3002);
        expect(result.tag, ErrorTag.timeout);
        expect(result.message, 'slow');
      });

      test('maps HttpException', () {
        final result = mapException(const HttpException('500'), stack);

        expect(result.code, 3003);
        expect(result.tag, ErrorTag.http);
      });

      test('maps TlsException before the generic IOException', () {
        final result = mapException(const TlsException('bad cert'), stack);

        expect(result.code, 3004);
        expect(result.tag, ErrorTag.tls);
      });

      test('maps FileSystemException', () {
        final result = mapException(
          const FileSystemException('denied', '/tmp/x'),
          stack,
        );

        expect(result.code, 3005);
        expect(result.tag, ErrorTag.fileSystem);
      });
    });

    group('parsing', () {
      test('maps FormatException', () {
        final result = mapException(const FormatException('nope'), stack);

        expect(result.code, 4001);
        expect(result.tag, ErrorTag.format);
        expect(result, isA<ParseException>());
      });

      test('maps JsonUnsupportedObjectError', () {
        final error = JsonUnsupportedObjectError(Object());
        final result = mapException(error, stack);

        expect(result.code, 4002);
        expect(result.tag, ErrorTag.json);
        expect(result.message, error.toString());
      });
    });

    test('maps an unknown object to UnknownException', () {
      final result = mapException(Object(), stack);

      expect(result.code, 9001);
      expect(result.tag, ErrorTag.unknown);
      expect(result.message, result.cause.toString());
      expect(result, isA<UnknownException>());
    });

    test('keeps the original stack trace', () {
      final result = mapException(Object(), stack);

      expect(result.stackTrace, same(stack));
    });
  });
}

// ignore_for_file: depend_on_referenced_packages

import 'dart:developer' as developer;

import 'package:injectable/injectable.dart';
import 'package:logging/logging.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';

@singleton
class Diagnostics {
  static const String NAME = 'DIAG';

  void log(String message) {
    final String stackTrace = _fixedStackTrace(StackTrace.current);
    developer.log(
      '$stackTrace $message',
      name: NAME,
    );
  }

  void error(AppException exception) {
    final String stackTrace = _fixedStackTrace(StackTrace.current);
    developer.log(
      '$stackTrace ${exception.message}',
      name: NAME,
      level: Level.SEVERE.value,
    );
  }

  // TODO 2026-12-12, victorpalmero: this will be not shown in prod environment
  String _fixedStackTrace(StackTrace trace) {
    final traceMsg = trace
        .toString()
        .split('\n')[1]
        .replaceFirst("(.*[a-zA-Z])*.\(", '')
        .replaceAll('\).*', '');
    return '$traceMsg :';
  }
}

// loggear errores
// loggear cambios de pantallas
// loggear eventos de blocs con su data
// que los logs tengan la ruta de la pantalla
// redactar info sensible

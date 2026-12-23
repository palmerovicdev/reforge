import 'package:injectable/injectable.dart';
import 'package:reforge/core/diagnostics/domain/model/diagnostics_record.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';
import 'package:uuid/uuid.dart';

@singleton
class DiagnosticsRecordFactory {

  DiagnosticsRecord create(String message) {

    // TODO2026-12-18, victorpalmero: add scope and path

    return DiagnosticsRecord(
      uuid: const Uuid().v4(),
      message: message,
      scope: '',
      path: '',
      trace: _fixedStackTrace(StackTrace.current),
      timestamp: DateTime.timestamp(),
    );
  }

  DiagnosticsRecord exception(AppException exception) {

    // TODO2026-12-18, victorpalmero: add scope and path

    return DiagnosticsRecord(
      uuid: const Uuid().v4(),
      message: exception.message ?? '',
      scope: '',
      path: '',
      trace: _fixedStackTrace(StackTrace.current),
      timestamp: DateTime.timestamp(),
    );
  }

  String _fixedStackTrace(StackTrace trace) {
    final traceMsg = trace
        .toString()
        .split('\n')[1]
        .replaceFirst('(.*[a-zA-Z])*.(', '')
        .replaceAll(').*', '');
    return '$traceMsg :';
  }
}

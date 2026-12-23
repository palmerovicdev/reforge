import 'package:injectable/injectable.dart';
import 'package:reforge/core/diagnostics/application/diagnostics_service.dart';
import 'package:reforge/core/diagnostics/domain/model/diagnostics_record_factory.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';

@singleton
class Diagnostics {
  new({
    required this._diagnosticsService,
    required this._diagnosticsRecordFactory,
  });

  final DiagnosticsService _diagnosticsService;
  final DiagnosticsRecordFactory _diagnosticsRecordFactory;

  void log(String message) =>
      _diagnosticsService.record(_diagnosticsRecordFactory.create(message));

  void error(AppException exception) => _diagnosticsService.record(
    _diagnosticsRecordFactory.exception(exception),
  );
}

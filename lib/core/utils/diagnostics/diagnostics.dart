// ignore_for_file: depend_on_referenced_packages

import 'package:injectable/injectable.dart';
import 'package:reforge/core/utils/diagnostics/application/diagnostics_service.dart';
import 'package:reforge/core/utils/diagnostics/domain/model/diagnostics_record_factory.dart';
import 'package:reforge/core/utils/error/exceptions/app_exception.dart';

@singleton
class Diagnostics {
  final DiagnosticsService _diagnosticsService;
  final DiagnosticsRecordFactory _diagnosticsRecordFactory;

  Diagnostics({
    required DiagnosticsService diagnosticsService,
    required DiagnosticsRecordFactory diagnosticsRecordFactory,
  }) : _diagnosticsService = diagnosticsService,
       _diagnosticsRecordFactory = diagnosticsRecordFactory;

  void log(String message) => _diagnosticsService.record(_diagnosticsRecordFactory.create(message));

  void error(AppException exception) => _diagnosticsService.record(_diagnosticsRecordFactory.exception(exception));
}
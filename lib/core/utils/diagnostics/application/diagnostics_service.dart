import 'dart:developer';

import 'package:injectable/injectable.dart';
import 'package:reforge/core/utils/diagnostics/application/diagnostics_loop.dart';
import 'package:reforge/core/utils/diagnostics/application/diagnostics_processor.dart';
import 'package:reforge/core/utils/diagnostics/domain/model/diagnostics_record.dart';

@singleton
class DiagnosticsService {
  late final DiagnosticsLoop _loop;

  final List<DiagnosticProcessor> _processors = [];

  DiagnosticsService() {
    _loop = DiagnosticsLoop(_handle);
  }

  Future<void> _handle(DiagnosticsRecord record) async {
    for (final processor in _processors) {
      try {
        processor.process(record);
      } catch (err) {
        log('Error processing diagnostics record: $err');
      }
    }
  }

  // TODO 2026-12-12, victorpalmero: debe crearse el record con el record factory
  void record(DiagnosticsRecord record) => _loop.record(record);

  void addProcessor(DiagnosticProcessor processor) =>
      _processors.contains(processor) ? null : _processors.add(processor);
}

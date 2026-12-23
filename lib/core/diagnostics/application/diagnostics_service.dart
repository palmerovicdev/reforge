import 'dart:developer';

import 'package:injectable/injectable.dart';
import 'package:reforge/core/diagnostics/application/diagnostics_loop.dart';
import 'package:reforge/core/diagnostics/application/diagnostics_processor.dart';
import 'package:reforge/core/diagnostics/domain/model/diagnostics_record.dart';

@singleton
class DiagnosticsService {
  new() {
    _loop = DiagnosticsLoop(_handle);
  }

  late final DiagnosticsLoop _loop;

  final List<DiagnosticProcessor> _processors = [];

  Future<void> _handle(DiagnosticsRecord record) async {
    for (final processor in _processors) {
      try {
        processor.process(record);
      } catch (err) {
        log('Error processing diagnostics record: $err');
      }
    }
  }

  // TODO2026-12-12, victorpalmero: debe crearse el record con el record factory
  void record(DiagnosticsRecord record) => _loop.record(record);

  void addProcessor(DiagnosticProcessor processor) =>
      _processors.contains(processor) ? null : _processors.add(processor);
}

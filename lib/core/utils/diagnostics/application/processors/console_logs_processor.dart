import 'dart:io';

import 'package:reforge/core/utils/diagnostics/application/diagnostics_processor.dart';
import 'package:reforge/core/utils/diagnostics/domain/model/diagnostics_record.dart';

class ConsoleLogsProcessor implements DiagnosticProcessor {

  @override
  void process(DiagnosticsRecord record) {
    final isProd = Platform.environment['FLAVOR'] == 'prod';
    if (isProd) return;

    // TODO 2026-12-12, victorpalmero: hacer el log a consola usando lo que se debe usar
  }
}

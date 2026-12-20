import 'dart:io';

import 'package:reforge/core/diagnostics/application/diagnostics_processor.dart';
import 'package:reforge/core/diagnostics/domain/model/diagnostics_record.dart';

class ConsoleLogsProcessor implements DiagnosticProcessor {

  @override
  void process(DiagnosticsRecord record) {
    final isProd = Platform.environment['FLAVOR'] == 'prod';
    if (isProd) return;

    // 1. sanitizer
    // 2. formatter
  }

}

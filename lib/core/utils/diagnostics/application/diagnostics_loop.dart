import 'dart:async';
import 'dart:developer';

import 'package:reforge/core/utils/diagnostics/domain/model/diagnostics_record.dart';

class DiagnosticsLoop {
  final _inbox = StreamController<DiagnosticsRecord>();
  Future<void>? _loop;
  final Future<void> Function(DiagnosticsRecord) handle;

  DiagnosticsLoop(this.handle) {
    start();
  }

  void start() => _loop ??= _drain();

  void record(DiagnosticsRecord record) => _inbox.add(record);

  Future<void> _drain() async {
    await for (final event in _inbox.stream) {
      try {
        await handle(event);
      } catch (err) {
        log('Error in diagnostics: $err');
      }
    }
  }

  Future<void> stop() async {
    await _inbox.close();
    await _loop;
  }
}

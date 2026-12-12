import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:flutter/foundation.dart';

@serialize
class DiagnosticsRecord {
  String uuid;
  String message;
  String scope;
  String path;
  String trace;
  DateTime timestamp;
  DiagnosticLevel level;
  Map<String, dynamic>? data;

  new({
    required this.uuid,
    required this.message,
    required this.scope,
    required this.path,
    required this.trace,
    required this.timestamp,
    this.level = DiagnosticLevel.info,
    this.data,
  });

  Future<Map<String, dynamic>> toJson() => compute((_) => toMap(), this);

  Map<String, dynamic> toMap() => {
    'uuid': uuid,
    'message': message,
    'scope': scope,
    'path': path,
    'trace': trace,
    'timestamp': timestamp.toIso8601String(),
    'level': level.name,
    'data': data,
  };
}

enum DiagnosticLevel {
  info,
  warning,
  error,
}

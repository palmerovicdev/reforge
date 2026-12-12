
import 'package:reforge/core/utils/diagnostics/domain/model/diagnostics_record.dart';

abstract class DiagnosticProcessor {
  void process(DiagnosticsRecord record);
  void clean();
}
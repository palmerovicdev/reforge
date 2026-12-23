import 'package:reforge/core/diagnostics/application/diagnostics_processor.dart';
import 'package:reforge/core/diagnostics/domain/model/diagnostics_record.dart';

class ReportsProcessor implements DiagnosticProcessor {
  @override
  void process(DiagnosticsRecord record) {
    // 1. pasar funcion de sanitizacion para hacer [RECORD] la info sensible
    //  segun env
    // 2. escribir record en el buffer
    // 3. revisar si se alcanzo objetivo por peso de archivo, cantidad de logs
    //  o tiempo
    // 4. si se alcanzo objetivo, hacer flush a archivo de reporte y
    //  limpiar buffer
  }
}

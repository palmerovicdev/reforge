// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get hello => 'Hola';

  @override
  String get errorDbBusy =>
      'La base de datos está ocupada. Inténtalo de nuevo.';

  @override
  String get errorDbLocked =>
      'La base de datos está bloqueada por otra operación.';

  @override
  String get errorDbReadOnly => 'La base de datos es de solo lectura.';

  @override
  String get errorDbCorrupt => 'Los datos guardados están dañados.';

  @override
  String get errorDbDiskFull => 'No queda espacio en el dispositivo.';

  @override
  String get errorDbIo => 'No se pudo leer el almacenamiento del dispositivo.';

  @override
  String get errorDbCantOpen =>
      'No se pudo abrir la base de datos de la aplicación.';

  @override
  String get errorDbNotADb => 'El archivo de base de datos no es válido.';

  @override
  String get errorDbUnique => 'Este registro ya existe.';

  @override
  String get errorDbNotNull => 'Falta un campo obligatorio.';

  @override
  String get errorDbForeignKey => 'Este registro está vinculado a otros datos.';

  @override
  String get errorDbConstraint =>
      'Los datos no cumplen las reglas de la base de datos.';

  @override
  String get errorDbInvalidData => 'Algunos valores no son válidos.';

  @override
  String get errorDbRollback => 'No se pudo deshacer el cambio.';

  @override
  String get errorDbGeneric => 'Ocurrió un problema con la base de datos.';

  @override
  String get errorDbStateError => 'La operación de la base de datos falló.';

  @override
  String get errorPlatformGeneric => 'El sistema rechazó la solicitud.';

  @override
  String get errorPluginMissing =>
      'Esta función no está disponible en este dispositivo.';

  @override
  String get errorFramework => 'Ocurrió un problema en la pantalla.';

  @override
  String get errorNetworkUnreachable => 'Sin conexión a internet.';

  @override
  String get errorTimeout => 'La solicitud tardó demasiado.';

  @override
  String get errorHttp => 'El servidor devolvió un error.';

  @override
  String get errorTls => 'La conexión no es segura.';

  @override
  String get errorFileSystem => 'No se pudo acceder al archivo.';

  @override
  String get errorFormat => 'Los datos tienen un formato inválido.';

  @override
  String get errorJson => 'No se pudieron leer los datos.';

  @override
  String get errorUnknown => 'Ocurrió un error inesperado.';

  @override
  String get retry => 'Reintentar';

  @override
  String get dismiss => 'Cerrar';
}

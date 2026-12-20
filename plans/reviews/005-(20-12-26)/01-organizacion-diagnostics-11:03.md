# 01 · Organización del subsistema de diagnósticos — ReForge

- **Fecha:** 20-12-2026 11:03 · **Ampliado:** 20-12-2026 11:21 (sección 6)
- **Alcance:** `../../../lib/core/diagnostics` completo, su cableado en `lib/app/di/`, `lib/features/home/presentation/home_page.dart:20`, `docs/architecture.md` §3, §9 y §11, `build.yaml`, `android/app/build.gradle.kts` y las fuentes en pub-cache de `injectable_generator` 3.1.3 y `analyzer_kit_annotation` 2.0.0. Continúa el hallazgo 2.2 de `plans/reviews/004-(20-12-26)/01-revision-arquitectura-08:07.md`, que documentó el fallo silencioso; aquí se responde solo la pregunta de organización.
- **Punto de comparación:** árbol de trabajo sobre `HEAD a81caf9`.
- **Verificación ejecutada:** `flutter analyze` → **2 issues**, ambos `info` y ambos en archivo generado (`deprecated_member_use` en `lib/core/l10n/app_localizations.dart:90-91`). `flutter test` → **38 pruebas aprobadas**; ninguna cubre diagnósticos.
- **Conclusión:** el subsistema funciona por fuera y no está organizado por dentro. El contenedor (`core/utils/`) no corresponde a su tamaño y ciclo de vida; las capas no usan el vocabulario del proyecto; el contrato de procesador es síncrono y no puede sostener el bucle serial que promete; y el cableado en DI no existe. La propuesta es mover el módulo a `lib/core/diagnostics/`, ordenarlo en `domain` / `application` / `infrastructure`, cablear los procesadores desde un módulo de DI y corregir el registro y el flavor en el mismo recorrido.

---

## 1. Flujo actual de punta a punta

**Cómo viaja hoy un registro**

```
HomePage.build()                                   [features/home/presentation/home_page.dart:20]
  → getIt<Diagnostics>().log('HomePage')           [core/utils/diagnostics/diagnostics.dart:8-22]
  → DiagnosticsRecordFactory.create(message)       [domain/model/diagnostics_record_factory.dart:9-21]
      · Uuid().v4()                                [:14]
      · StackTrace.current dentro del factory      [:18]
      · level = info por defecto                   [domain/model/diagnostics_record.dart:22]
  → DiagnosticsService.record(record)              [application/diagnostics_service.dart:29]
  → DiagnosticsLoop.record → StreamController.add  [application/diagnostics_loop.dart:17]
  → _drain() serial: await handle(event)           [:19-27]
  → DiagnosticsService._handle(record)             [application/diagnostics_service.dart:18-26]
  → for (processor in _processors)                 [:19]  ← lista vacía
  → process(record)                                [application/diagnostics_processor.dart:5]
  → registro descartado
```

**Qué existe hoy y dónde**

```
lib/core/utils/diagnostics/
├── diagnostics.dart                      fachada @singleton (log / error)
├── application/
│   ├── diagnostics_service.dart          orquesta: lista de procesadores + handle
│   ├── diagnostics_loop.dart             cola serial sobre StreamController
│   ├── diagnostics_processor.dart        contrato síncrono: void process(record)
│   └── processors/
│       ├── console_logs_processor.dart   decide con Platform.environment['FLAVOR']
│       ├── reports_processor.dart        comentarios del pipeline, sin código
│       ├── reports_processor/            4 archivos vacíos (buffer, file manager, sender)
│       └── utils/diagnostics_sanitizer.dart   archivo vacío
└── domain/model/
    ├── diagnostics_record.dart           clase mutable, sin Equatable, con @serialize
    └── diagnostics_record_factory.dart   crea el registro con uuid, tiempo y traza
```

**Qué registra el DI hoy**

`injector.config.dart:39-64` registra solo `DiagnosticsService`, `DiagnosticsRecordFactory` y `Diagnostics`. Ningún procesador. `DiagnosticsService.addProcessor` (`application/diagnostics_service.dart:31-32`) no tiene llamadores en `lib/` ni en `test/`; por eso `_processors` (`:12`) queda vacío y el bucle recorre una lista vacía.

**Qué promete el diseño (excalidraw) y qué no está**

`plans/features/diagnostics.excalidraw` describe un pipeline de reportes con `ReportBuffer` (peso, cantidad, tiempo), `ReportFileManager` (flush, rotación, retención), `ReportSender` (zip + compartir o envío directo) y `DiagnosticRecordSanitizer` (esconde datos personales en prod). Hoy esos cuatro colaboradores son archivos de una línea.

---

## 2. Hallazgos explicados

### 2.1 `core/utils/` no es el contenedor de un subsistema

**Qué pasa hoy.** `lib/core/utils/` contiene `constants/`, `error/`, `extensions/`, `generics/` y `diagnostics/`. Los cuatro primeros son primitivas sin estado: constantes, una taxonomía de errores, extensiones y un estado genérico. `diagnostics/` tiene estado propio (un bucle que arranca en el constructor), inyección de dependencias, escritura de archivos, buffer, retención y envío. El precedente del proyecto para un subsistema de `core/` es `core/database/`: carpeta de primer nivel con sus propias subcarpetas por propósito.

**Por qué importa.** El mapa del proyecto miente en dos direcciones. Quien busca infraestructura compartida no encuentra diagnósticos donde esperaría (`core/`), sino escondido bajo `utils/`; y quien entra a `utils/` esperando helpers pequeños encuentra un módulo con ciclo de vida. Eso encarece la primera lectura y hace que el módulo crezca sin que nadie revise su forma, porque "es un util".

**Opciones.**

- **A) Mover el módulo a `lib/core/diagnostics/`.**
  - Costo: mecánico pero ancho (imports en `diagnostics.dart`, `home_page.dart` y el DI generado; regenerar `injector.config.dart`; actualizar `docs/architecture.md` §3 y §9).
  - Contrapartida: un diff grande de rutas que no cambia comportamiento; hay que hacerlo en un commit propio para que la revisión no mezcle mudanza y arreglos.
- **B) Dejarlo en `core/utils/` y documentar que es la excepción.**
  - Costo: cero.
  - Contrapartida: consagra la ambigüedad; el siguiente subsistema (por ejemplo, analítica o caché) tendrá que decidir de nuevo y probablemente copie el patrón equivocado.
- **C) Moverlo a `lib/features/diagnostics/`.**
  - Costo: alto y conceptualmente incorrecto.
  - Contrapartida: no es negocio de producto ni tiene presentación; lo usan todas las zonas y `core/` es su dueño natural.
- **D) Moverlo a `lib/app/diagnostics/`.**
  - Costo: medio.
  - Contrapartida: `app/` es composición y la feature de tema; diagnósticos no se compone en la raíz ni lo observan las pantallas como el tema.

**Recomendación: A.** El criterio: una carpeta de `core/` merece primer nivel cuando tiene ciclo de vida, DI o IO propios; `utils/` se queda con primitivas sin estado. Dejaría de aplicar si el módulo se redujera a un único archivo sin estado, cosa que el diseño del excalidraw descarta.

### 2.2 Las capas no usan el vocabulario del proyecto y mezclan responsabilidades

**Qué pasa hoy.**

- `domain/model/` no existe en el resto del proyecto: las features usan `domain/entities/` (`docs/architecture.md` §1 y §3).
- Los procesadores viven bajo `application/` pero son adaptadores que tocan el mundo: consola, archivos, envío. La capa de aplicación debería orquestar, no escribir archivos.
- `DiagnosticsRecordFactory` vive en `domain/model/` pero usa `Uuid` y `StackTrace.current` (`domain/model/diagnostics_record_factory.dart:4,14,18`): son insumos de infraestructura, no de dominio.
- `DiagnosticsRecord` es mutable, sin `Equatable` y con `toJson` que usa `compute` de `flutter/foundation` (`domain/model/diagnostics_record.dart:2,5-13,26`). El dominio del proyecto es inmutable y sin Flutter (`AGENTS.md`, "Estado y modelos inmutables con `Equatable`").
- `@serialize` convive con un `toMap()` manual (`domain/model/diagnostics_record.dart:4,28-37`). La anotación de `analyzer_kit` genera el método por quick fix; tener ambos deja dos fuentes de verdad para el mismo formato.

**Por qué importa.** La estructura actual no dice dónde va cada cosa nueva. Cuando llegue el pipeline de reportes, `ReportBuffer` y `ReportFileManager` no tienen capa natural y terminarán dentro de `application/processors/`, que es justo lo que el excalidraw evita. Además, un dominio con Flutter y mutabilidad obliga a que cualquier consumidor (tests, futuros procesadores) cargue con reglas que el resto del proyecto ya no usa.

**Estructura propuesta.**

```
lib/core/diagnostics/
├── diagnostics.dart                          # fachada pública @singleton: log / warning / error
├── domain/
│   ├── entities/
│   │   ├── diagnostics_record.dart           # final, inmutable, Equatable, copyWith
│   │   └── diagnostic_level.dart             # info / warning / error
│   └── ports/
│       └── diagnostic_processor.dart         # contrato de salida (Future<void> process)
├── application/
│   ├── diagnostics_service.dart              # orquesta: recibe List<DiagnosticProcessor>
│   ├── diagnostics_loop.dart                 # cola serial, cierre seguro
│   └── diagnostics_record_factory.dart       # uuid, tiempo, traza del llamador, level
└── infrastructure/
    ├── console/
    │   └── console_logs_processor.dart       # formatea y escribe en consola
    ├── reports/
    │   ├── reports_processor.dart            # orquesta buffer → archivo → envío
    │   ├── report_buffer.dart                # acumula: peso, cantidad, tiempo
    │   ├── report_file_manager.dart          # flush, rotación, retención
    │   ├── report_sender.dart                # zip + canal de envío
    │   ├── report_sanitizer.dart             # [REDACTED] en prod
    │   └── reports_config.dart               # límites y ventanas configurables
    ├── serialization/
    │   └── diagnostics_record_mapper.dart    # toMap / toJson / compute (fuera del dominio)
    └── environment/
        └── app_environment.dart              # flavor real del build, inyectado
```

**Tabla de mudanza**

| Hoy | Propuesta | Motivo |
|---|---|---|
| `domain/model/diagnostics_record.dart` | `domain/entities/diagnostics_record.dart` | Vocabulario del proyecto; inmutable y `Equatable` |
| `domain/model/diagnostics_record_factory.dart` | `application/diagnostics_record_factory.dart` | Usa uuid, tiempo y stack: es aplicación, no dominio |
| `application/diagnostics_processor.dart` | `domain/ports/diagnostic_processor.dart` | Es un puerto de salida que la aplicación consume |
| `application/processors/console_logs_processor.dart` | `infrastructure/console/console_logs_processor.dart` | Adaptador de consola |
| `application/processors/reports_processor.dart` | `infrastructure/reports/reports_processor.dart` | Adaptador de archivos |
| `application/processors/reports_processor/*` | `infrastructure/reports/*` | Colaboradores del pipeline de reportes |
| `application/processors/utils/diagnostics_sanitizer.dart` | `infrastructure/reports/report_sanitizer.dart` | Vive con el pipeline que lo usa |
| `toMap` / `toJson` en la entidad | `infrastructure/serialization/diagnostics_record_mapper.dart` | El formato es un contrato de transporte, no de dominio |

**Opciones.**

- **A) Tres capas con `infrastructure/` para los adaptadores.**
  - Costo: un término nuevo en el proyecto, documentado en `docs/architecture.md` §9.
  - Contrapartida: dos vocabularios (`data` en features, `infrastructure` en este módulo de core); hay que explicar por qué.
- **B) Tres capas con `data/` en vez de `infrastructure/`.**
  - Costo: ninguno de vocabulario.
  - Contrapartida: `data` en este proyecto significa "modelos + repositorios que implementan contratos de dominio"; aquí no hay ni modelos Drift ni repositorios, y el nombre invita a meter la base de datos.
- **C) Dejar `application/processors/` como hoy.**
  - Costo: cero.
  - Contrapartida: la aplicación termina conteniendo IO y archivos; el pipeline de reportes no tiene dónde crecer.

**Recomendación: A.** El criterio: el nombre de la capa debe describir lo que hace, y aquí lo que hace es adaptar el mundo exterior (consola, archivos, entorno). Si el equipo prefiere un solo vocabulario, B es aceptable con la misma estructura interna; lo que no conviene es C. Dejaría de aplicar A si `core/` adopta `infrastructure/` como término general para todos sus subsistemas, en cuyo caso se documenta una vez y se reutiliza.

### 2.3 El contrato del procesador es síncrono y rompe el bucle serial

**Qué pasa hoy.** `DiagnosticProcessor.process` devuelve `void` (`application/diagnostics_processor.dart:5`). El bucle hace `await handle(event)` (`application/diagnostics_loop.dart:21`), pero dentro de `_handle` la llamada `processor.process(record)` no se espera (`application/diagnostics_service.dart:21`). Un `try/catch` síncrono no atrapa el fallo de una escritura asíncrona.

**Por qué importa.** El diseño del excalidraw exige flush a archivo, rotación y envío: todo IO asíncrono. Con el contrato actual, `ReportsProcessor` tendría que lanzar futuros sin esperarlos, y entonces (a) el orden serial que promete el bucle deja de cumplirse, (b) un error de disco queda como `Future` no manejado y (c) dos registros pueden competir por el mismo buffer. El bucle se vuelve una ilusión de serialidad.

**Opciones.**

- **A) `Future<void> process(DiagnosticsRecord)` y `await` en el servicio.**
  - Costo: bajo; `ConsoleLogsProcessor` pasa a `async` trivial.
  - Contrapartida: un flush lento bloquea los registros siguientes (backpressure). Es el comportamiento correcto para un archivo de auditoría, pero hay que aceptarlo explícitamente.
- **B) Mantener `void` y darle al procesador de reportes su propia cola interna con política de descarte.**
  - Costo: medio; dos colas y una política que explicar.
  - Contrapartida: el orden entre procesadores deja de ser responsabilidad del servicio; se gana latencia y se pierde trazabilidad.
- **C) `FutureOr<void>` y `await` cuando sea futuro.**
  - Costo: bajo.
  - Contrapartida: el tipo miente sobre la naturaleza del trabajo; obliga a un `await` condicional en cada llamada.

**Recomendación: A.** El criterio: el bucle existe para ordenar, y ordenar IO exige esperarlo. Si más adelante la latencia de log en producción importa más que el orden, se cambia a B con una política de descarte documentada y testeada, no antes.

### 2.4 El cableado en DI no existe y el generador no resuelve `List<T>`

**Qué pasa hoy.** `DiagnosticsService.addProcessor` no se llama desde ningún lugar (`application/diagnostics_service.dart:31-32`); el DI solo registra servicio, factory y fachada (`lib/app/di/injector.config.dart:39-64`). La tentación natural es escribir `DiagnosticsService({required List<DiagnosticProcessor> processors})`, pero `injectable_generator` 3.1.3 no resuelve listas: su resolvedor de dependencias no trata `List`/`Iterable` como colección de registros (verificado en `~/.pub-cache/hosted/pub.dev/injectable_generator-3.1.3/lib/resolvers/dependency_resolver.dart`; no hay manejo de tipo lista). Un constructor con `List<DiagnosticProcessor>` fallaría en la generación.

**Por qué importa.** Sin registro no hay diagnósticos: es el fallo silencioso de `004-01` 2.2. Y si se resuelve mal (por ejemplo, llamando `addProcessor` desde `bootstrap`), el composition root empieza a conocer detalles internos del módulo y los tests tienen que replicar ese cableado a mano.

**Opciones.**

- **A) Un `@module` de DI que provee `DiagnosticsService` con los procesadores concretos.**
  - Costo: bajo; un archivo nuevo y regenerar el DI.
  - Contrapartida: el módulo conoce las implementaciones (es su trabajo), pero la aplicación sigue dependiendo solo del puerto.
- **B) `DiagnosticsService` recibe los procesadores concretos por constructor.**
  - Costo: bajo.
  - Contrapartida: la capa de aplicación importa infraestructura; se pierde la inversión que el puerto ya declara.
- **C) Llamar `addProcessor` desde `bootstrap()`.**
  - Costo: bajo.
  - Contrapartida: el arranque conoce el interior de diagnósticos; el registro queda fuera del DI y los tests lo olvidan.
- **D) Proveer `List<DiagnosticProcessor>` desde el módulo e inyectarla.**
  - Costo: bajo si el generador lo soporta.
  - Contrapartida: no está verificado; el generador resuelve tipos con argumentos, pero el registro de una lista como dependencia no es un caso documentado. No conviene apoyarse en ello sin probarlo.

**Recomendación: A.** Esbozo:

```dart
@module
abstract class DiagnosticsModule {
  @singleton
  DiagnosticsService provideDiagnosticsService(
    ConsoleLogsProcessor console,
    ReportsProcessor reports,
  ) => DiagnosticsService(processors: [console, reports]);
}
```

Los procesadores se marcan `@injectable` y `DiagnosticsService` deja de llevar `@singleton` en la clase para no duplicar el registro. El criterio: el cableado vive en composición y la aplicación depende del contrato. Si el número de procesadores crece y el módulo se vuelve una lista larga, D se prueba entonces con un test de arranque, no antes.

### 2.5 El flavor se lee de una fuente que no existe en el build

**Qué pasa hoy.** `ConsoleLogsProcessor` decide con `Platform.environment['FLAVOR'] == 'prod'` (`application/processors/console_logs_processor.dart:10`). El flavor de ReForge es un `productFlavor` de Gradle (`android/app/build.gradle.kts:30-41`, `dev` y `prod`) y `pubspec.yaml:48` fija `default-flavor: dev`. En móvil, `Platform.environment` no recibe el flavor: el corte nunca se activa y la consola escribiría también en producción si el procesador estuviera registrado. Además, `dart:io` en el procesador impide compilar para web.

**Por qué importa.** El filtro es la única protección entre un log de desarrollo y la consola de producción. Un filtro que no filtra es peor que no tenerlo, porque se asume que existe.

**Opciones.**

- **A) `AppEnvironment` inyectado, con `String.fromEnvironment('FLAVOR', defaultValue: 'dev')` y `kReleaseMode` como respaldo.**
  - Costo: bajo; una constante y un `--dart-define` en las configuraciones de ejecución.
  - Contrapartida: hay que mantener el `--dart-define` en cada IDE/CI; si falta, el default es `dev` y el corte no se activa en un build de producción mal configurado.
- **B) Solo `kReleaseMode`/`kDebugMode` de `flutter/foundation`.**
  - Costo: cero configuración.
  - Contrapartida: no distingue un futuro flavor `staging`; y un build de release de desarrollo se trataría como producción.
- **C) Constante generada por el build (por ejemplo, desde Gradle o `flutter_gen`).**
  - Costo: alto; toca el build y la generación.
  - Contrapartida: una pieza más que mantener y regenerar; sobra mientras solo haya dos flavors.

**Recomendación: A**, con `isProd` calculado una vez y el `--dart-define` documentado junto al flavor. El criterio: se necesita una fuente real del build y una sola; `kReleaseMode` solo alcanza mientras no exista `staging`. Si el equipo prefiere cero configuración, B es defendible hoy y se cambia a A el día que aparezca el tercer flavor.

### 2.6 Los archivos vacíos esconden un diseño sin contratos

**Qué pasa hoy.** `report_buffer.dart`, `report_file_manager.dart`, `report_sender.dart` y `diagnostics_sanitizer.dart` tienen una línea cada uno. `ReportsProcessor.process` solo contiene los pasos en comentarios (`application/processors/reports_processor.dart:4-13`).

**Por qué importa.** Un archivo vacío no comunica "pendiente": comunica "existe". El lector no sabe si el contrato está decidido, quién llama a quién ni qué se puede testear. Y el procesador no se puede probar sin inventar los colaboradores, así que el pipeline queda sin RED posible.

**Opciones.**

- **A) Definir los contratos ahora y dejar las implementaciones para cuando exista la decisión de producto.**
  - Costo: bajo; cuatro interfaces pequeñas y un `ReportsConfig`.
  - Contrapartida: se compromete una forma antes de tener el caso real; si el envío cambia, las firmas cambian.
- **B) Borrar los archivos vacíos hasta que empiece la feature de reportes.**
  - Costo: cero.
  - Contrapartida: se pierde la intención del excalidraw; el siguiente que retome tiene que releer el diagrama.
- **C) Dejarlos como están.**
  - Costo: cero.
  - Contrapartida: ruido permanente y falsa sensación de avance.

**Recomendación: A para `ReportBuffer` y `ReportSanitizer`** (son puros y testeables ya: acumulan y transforman), **B para `ReportFileManager` y `ReportSender`** hasta que se decida dónde viven los archivos y por dónde se envían (sección 5). El criterio: un contrato se escribe cuando su responsabilidad es estable; el almacenamiento y el transporte dependen de decisiones abiertas.

### 2.7 El registro no es inmutable, el nivel de error se pierde y la traza apunta a la fachada

**Qué pasa hoy.**

- `DiagnosticsRecord` declara campos no `final` y no implementa igualdad (`domain/model/diagnostics_record.dart:5-13`), contra la convención del proyecto.
- `DiagnosticsRecordFactory.exception()` no fija `level`, así que un error sale como `info` (`domain/model/diagnostics_record_factory.dart:23-35`; el default está en `diagnostics_record.dart:22`).
- `_fixedStackTrace` hace `split('\n')[1]` sin comprobar longitud y su regex termina devolviendo `archivo:línea` (`domain/model/diagnostics_record_factory.dart:37-44`). Además, `StackTrace.current` se evalúa dentro del factory: verificado con un script de tres frames, el frame 0 es el factory y el frame 1 es la fachada, nunca el llamador. Todas las llamadas comparten la misma forma de traza.
- `Uuid()` se instancia en cada llamada (`:14,28`).
- `toJson()` usa `compute` con un closure que captura `this` (`domain/model/diagnostics_record.dart:26`): funciona hoy porque todos los campos son enviables, pero cualquier valor no enviable en `data` rompe en runtime.
- El `TODO` de `DiagnosticsService.record` pide crear el registro con el factory (`application/diagnostics_service.dart:28`), pero la fachada ya lo hace (`diagnostics.dart:19-21`): el comentario está obsoleto y sugiere un cambio que no corresponde.

**Por qué importa.** Sin inmutabilidad ni igualdad, el registro no se puede comparar en tests ni usar como clave de deduplicación. Un error marcado como `info` no se filtra ni se prioriza. Y una traza que apunta a la fachada no sirve para encontrar el origen: es exactamente el dato que se necesita cuando el reporte llega desde producción.

**Opciones.**

- **A) Entidad inmutable con `Equatable` y `copyWith`; serialización en `infrastructure`; `level` obligatorio; traza capturada en la fachada y recortada.**
  - Costo: medio; toca la entidad, el factory, la fachada y el mapper.
  - Contrapartida: más archivos y un mapper que antes no existía.
- **B) Mantener la entidad mutable y corregir solo `level` y la traza.**
  - Costo: bajo.
  - Contrapartida: sigue violando la convención y la igualdad queda pendiente para cuando el pipeline de reportes la necesite.
- **C) Usar las anotaciones de `analyzer_kit` (`@copyWith`, `@overrideEquality`, `@serialize`) y borrar el código manual.**
  - Costo: bajo; es el patrón que ya usan `BaseState` y `AppThemeState`.
  - Contrapartida: el método generado por `@serialize` vive en la entidad y volvería a meter serialización en dominio; hay que configurarlo con `SerializeMethod.custom` o dejar el mapper.

**Recomendación: A con las anotaciones de C para igualdad y `copyWith`.** El criterio: el dominio sigue la regla del proyecto (inmutable, `Equatable`, sin Flutter) y el formato de transporte vive en infraestructura, donde `compute` y `dart:convert` son aceptables. `DiagnosticsRecordFactory.exception` fija `level: DiagnosticLevel.error`; `Diagnostics.log` captura `StackTrace.current` y el factory descarta los frames de `core/diagnostics` antes de guardar el primero. Dejaría de aplicar si el reporte necesitara el formato exacto en dominio por alguna razón de contrato externo, cosa que hoy no ocurre.

### 2.8 El ciclo de vida del bucle no está cerrado

**Qué pasa hoy.** `DiagnosticsLoop.stop()` existe (`application/diagnostics_loop.dart:29-32`) pero no se llama. `record()` hace `_inbox.add(record)` (`:17`) sin comprobar `isClosed`, así que un registro después de `stop()` lanza `StateError`. `_loop ??= _drain()` en `_start()` (`:11-15`) es redundante con el `Future<void>? _loop` y el constructor.

**Por qué importa.** En la app móvil el cierre no suele ejecutarse, pero los tests sí necesitan detener el bucle para no dejar `StreamController` abiertos; y un flush final al cerrar (cuando exista el pipeline de reportes) depende de que `stop()` sea parte del ciclo de vida, no un método decorativo.

**Opciones.**

- **A) Guardar `record` con `_inbox.isClosed` y documentar `stop()` para tests y cierre.**
  - Costo: bajo.
  - Contrapartida: un registro después del cierre se pierde en silencio; hay que decidir si se ignora o se registra en consola.
- **B) Exponer `close()` en la fachada y llamarlo desde el ciclo de vida de la app.**
  - Costo: medio; toca `bootstrap`/`App`.
  - Contrapartida: la app móvil no tiene un cierre confiable; el beneficio llega recién con el flush final.
- **C) Dejarlo como está.**
  - Costo: cero.
  - Contrapartida: tests con recursos abiertos y un `StateError` latente.

**Recomendación: A ahora, B cuando exista el flush final de reportes.** El criterio: el cierre importa cuando hay algo que vaciar; hoy solo hay una cola en memoria.

### 2.9 No hay tests del subsistema

**Qué pasa hoy.** `test/` solo cubre errores y el BLoC del tema. No hay `test/core/diagnostics/`.

**Por qué importa.** Es el módulo con más estado y IO del proyecto y el único sin red. Los defectos de 2.3, 2.4, 2.5 y 2.7 son exactamente los que un test de orden, de nivel y de flavor detectaría.

**Opciones.**

- **A) Tests por interfaz pública con procesadores falsos.**
  - Costo: bajo-medio.
  - Contrapartida: hay que exponer el servicio o la fachada de forma testeable (el `@module` de 2.4 ya lo permite).
- **B) Tests solo del pipeline de reportes cuando exista.**
  - Costo: bajo.
  - Contrapartida: los bugs actuales siguen sin red hasta entonces.

**Recomendación: A.** Mínimo: orden serial con dos procesadores (uno con retraso), aislamiento de fallos por procesador, `exception()` con `level.error`, y sanitizador que redacta solo en prod. Criterio: cada regla que el módulo declara en su documentación merece un test que la fije.

---

## 3. Riesgos transversales

- **Documentación.** `docs/architecture.md` §3 (árbol), §9 (descripción del subsistema) y §11 (desviaciones) citan las rutas actuales y el estado "sin cablear". Si se mueve el módulo, los tres cambian en el mismo commit. El checklist de `AGENTS.md` no menciona subsistemas de `core/` con capas propias; conviene agregar una línea para que la próxima revisión no lo trate como un util.
- **DI generado.** `lib/app/di/injector.config.dart` no se edita a mano; el `@module` nuevo exige `dart run build_runner build` y revisar el diff generado. Un registro duplicado (`@singleton` en la clase y en el módulo) rompe el arranque.
- **Consumidor en la UI.** `home_page.dart:20` llama `getIt<Diagnostics>().log('HomePage')` dentro de `build`, así que crea un registro por reconstrucción. Al cablear los procesadores, ese log se vuelve visible y ruidoso: moverlo a `initState` (la página pasaría a `StatefulWidget`) o quitarlo. Es independiente de la organización, pero el cableado lo expone.
- **`dart:io` y `path_provider`.** `core/database` ya usa `path_provider`; el módulo de diagnósticos puede usar IO, pero el dominio no. Mantener `dart:io` fuera de `domain/` y `application/` evita que el contrato se vuelva imposible de testear en la VM.
- **Serialización.** `@serialize` sin método generado es solo una anotación de quick fix; el `toMap` manual es la fuente de verdad. Si se mueve la serialización a infraestructura, borrar la anotación o aplicarla con `SerializeMethod.custom` para que no queden dos formatos.
- **Almacenamiento de reportes.** Elegir `getTemporaryDirectory()` o `getApplicationSupportDirectory()` cambia la retención: el sistema puede borrar temporales entre arranques. Es una decisión de producto (sección 5) que afecta el contrato de `ReportFileManager`.
- **Estado actual verificado.** `flutter analyze` limpio salvo dos `info` en archivo generado; `flutter test` con 38 pruebas aprobadas. Cualquier mudanza debe dejar ambos iguales o mejores, y agregar los tests de diagnósticos que hoy faltan.

---

## 4. Hoja de ruta

Ordenada por costo de equivocarse, no por gravedad percibida. Cada paso es verificable por separado.

1. **Corregir los bugs del registro y encender el procesador de consola** (2.5, 2.7 parcial, 2.4 mínimo): `level.error` en `exception()`, flavor desde `AppEnvironment`, traza capturada en la fachada, `ConsoleLogsProcessor` registrado. Es barato, elimina el fallo silencioso y no depende de la mudanza.
2. **Mover el módulo a `lib/core/diagnostics/` y renombrar `domain/model` → `domain/entities`** (2.1, 2.2): commit mecánico, imports y DI regenerado, `docs/architecture.md` §3/§9/§11 al día. Hacerlo antes de agregar archivos nuevos evita mover dos veces.
3. **Volver inmutable el registro y sacar la serialización del dominio** (2.2, 2.7): `Equatable` + `copyWith`, mapper en `infrastructure/serialization`, tests de igualdad y del mapper.
4. **Cambiar el contrato a `Future<void>` y cablear por `@module`** (2.3, 2.4): tests de orden y de aislamiento de fallos.
5. **Definir el pipeline de reportes** (2.6): contratos de buffer y sanitizador con implementación y tests; file manager y sender como contratos hasta la decisión de producto.
6. **Cerrar el ciclo de vida y la documentación** (2.8, 3): guardas del loop, `stop()` en tests, limpiar el `TODO` obsoleto y los archivos vacíos que no se hayan definido.

El paso 1 es el único urgente: mientras los procesadores no estén registrados, todo lo demás es estructura sobre un módulo que no produce nada.

---

## 5. Decisiones abiertas

- **Destino de los reportes.** El excalidraw menciona compartir y envío directo a desarrollo. Elegir uno define el contrato de `ReportSender` y si hace falta un endpoint, credenciales o solo el share sheet del sistema.
- **Retención y límites.** Tamaño máximo por archivo, cantidad máxima de archivos, peso total y ventana de tiempo son valores de producto. También deciden si los archivos viven en temporales o en soporte de la aplicación.
- **Significado de `scope` y `path`.** Hoy ambos van vacíos. ¿`scope` es feature/pantalla y `path` la ruta de navegación, o `path` es el archivo de origen? La respuesta define la API de `Diagnostics.log` y lo que el sanitizador debe preservar.
- **Logs de consola en producción.** Si el equipo quiere consola en prod (por ejemplo, para builds internas), el flavor solo debe gobernar el pipeline de archivos y no el procesador de consola.
- **Nombre de la capa de adaptadores.** `infrastructure/` es preciso pero introduce un término nuevo; `data/` mantiene un solo vocabulario a costa de un nombre que en este proyecto significa otra cosa.
- **Alcance de la fachada.** ¿`Diagnostics` expone solo `log`/`error`, o también operaciones administrativas como `flush()` y `export()` para el pipeline de reportes? Si las expone, la fachada deja de ser un logger y pasa a ser la API del subsistema; conviene decidirlo antes de que la UI la use.

---

## 6. ¿Conviene extraerlo a un package?

**Respuesta corta:** no todavía. Un package resuelve distribución y versionado, no organización. La organización se arregla con las capas de la sección 2 y una frontera de importación; el package agrega una frontera de distribución encima, y hoy el módulo está acoplado a tipos de la app que un package no puede importar.

**Qué resolvería de verdad.**

- API pública forzada: solo la fachada se exporta y el resto vive en `src/`.
- Suite de tests independiente y ejecutable sin levantar la app.
- Versionado y reutilización entre proyectos.
- Una barrera física: si compila como package, no puede importar `AppException`, `ErrorTag` ni el flavor de la app.

**Qué cuesta hoy, concreto.**

1. **`AppException`.** `diagnostics.dart:6` y `domain/model/diagnostics_record_factory.dart:3` importan `core/utils/error/exceptions/app_exception.dart`. Un package no puede depender de la app: habría que invertir el contrato (un `DiagnosticsError` neutral, o `Object error` + `StackTrace`) y mapear `AppException` en la app. Es un cambio de API pública, no una mudanza.
2. **Flavor y configuración.** `AppEnvironment` es de la app; el package necesitaría un `DiagnosticsConfig` inyectado (`isProd`, límites de reportes, directorio).
3. **DI y codegen.** Los `@singleton` de `injectable` dentro del package obligan a un `@InjectableInit` propio o a `externalPackageModules` en la app; el `auto_register` de `build.yaml:14-18` no escanea packages. La salida más simple es sacar `injectable` del package y exponer una factory (`createDiagnostics(config, processors)`) que la app registra en su DI. Aun así quedan dos `build_runner` y dos configuraciones que mantener sincronizadas.
4. **Dependencias de plataforma.** `path_provider`, `dart:io` y `compute` hacen que el package sea Flutter, no Dart puro; o se inyectan el filesystem y el isolate desde la app. Cualquiera de las dos opciones agrega contratos que hoy no existen.
5. **Infraestructura del repo.** No hay `packages/`, `melos.yaml` ni workspace. El SDK es `^3.14.0`, así que se puede usar un pub workspace (`resolution: workspace`) para compartir lockfile, pero cada package corre su propio `build_runner` y su propio análisis.
6. **El acoplamiento es por diseño.** `AppException`, `ErrorTag`, el flavor y la l10n son del proyecto. Extraerlo ahora obliga a inventar contratos neutrales antes de tener el segundo consumidor que los justifique.

**Opciones.**

- **A) Quedarse en `lib/core/diagnostics/` (recomendado ahora).**
  - Costo: cero; ya está en curso.
  - Contrapartida: la frontera depende de disciplina, no del compilador. Se compensa con `src/` + lint (abajo).
- **B) Package local en el mismo repo (`packages/diagnostics`, path o workspace).**
  - Costo: medio-alto (desacoplar `AppException`, `DiagnosticsConfig`, factory en vez de `injectable`, CI y análisis por package).
  - Contrapartida: se paga la frontera sin obtener distribución; solo se amortiza si hay varias apps en el mismo repo.
- **C) Package publicado o privado (pub.dev o registry privado).**
  - Costo: alto (release, changelog, semver, CI de publicación, repositorio propio).
  - Contrapartida: solo se justifica con consumidores reales fuera del repo; un módulo de observabilidad con sanitización específica de la app no es candidato natural a publicarse.

**La frontera sin package (casi todo el beneficio, casi cero costo).**

- `lib/core/diagnostics/diagnostics.dart` exporta solo lo público; el resto pasa a `lib/core/diagnostics/src/`.
- Una regla de importación (lint o revisión) prohíbe importar `src/` desde fuera del módulo; `home_page.dart` solo puede ver la fachada.
- Tests en `test/core/diagnostics/` por la interfaz pública, con procesadores falsos.
- Esto da API forzada, tests independientes y la misma disciplina que un package, sin tocar DI, build ni CI.

**Cuándo extraer (criterios).**

- Aparece un segundo consumidor real (otra app o repositorio) o se necesita versionar el módulo por separado.
- La API ya es estable (`DiagnosticsRecord`, fachada, `DiagnosticsConfig`) y está desacoplada de `AppException`.
- El equipo acepta el costo de codegen/DI y de un job de CI aparte.
- Si se extrae, hacerlo primero como package local en workspace; publicar solo cuando haya terceros.

**Nota de estado.** Los archivos ya se movieron a `lib/core/diagnostics/` (renames en el índice) pero los imports internos siguen apuntando a `package:reforge/core/utils/diagnostics/...`; `flutter analyze` reporta **43 issues: 39 errores, 2 warnings y 2 infos**. Eso es independiente de la decisión de package y hay que cerrarlo antes de cualquier otra cosa: sin imports correctos no hay compilación ni tests.

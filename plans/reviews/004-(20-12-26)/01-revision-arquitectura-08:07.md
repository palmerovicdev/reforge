# 01 · Revisión de arquitectura — ReForge

- **Fecha:** 20-12-2026 08:07 · **Corregido:** 20-12-2026 09:50 · **Revisado de nuevo:** 20-12-2026 10:20 (ver sección 6)
- **Alcance:** `lib/` y `test/` completos en `HEAD e77bf6a` (árbol de trabajo limpio), contrastados con `docs/architecture.md`, `AGENTS.md`, `pubspec.yaml`, `build.yaml`, `l10n.yaml`, `analysis_options.yaml` y las fuentes en pub-cache de `drift` 2.35.4, `material_ui` 1.13.0, `analyzer_kit_annotation` 2.0.0 y el SDK de Flutter 3.50.3. La última revisión releyó el árbol indexado sobre `HEAD 4577113` (cambios aún sin commit): las conclusiones de `e77bf6a` se mantienen, actualizadas en 2.3, 2.4, 2.5 y 2.7.
- **Punto de comparación:** `HEAD e77bf6a`. Continúa `plans/reviews/003-(12-12-26)/01-verificacion-concurrencia-tema-10:40.md` y `plans/reviews/003-(12-12-26)/02-revision-modelo-data-draft-11:28.md`. Commits desde la última revisión: `cd8929e` (reagrupado de utilidades de `core/`), `1aa20d5` y `235c4c3` (diagnósticos), `8a51cf8` y `29ec240` (modelo de datos del tema), `a65066c` (casos de uso), `fb77916` y `8d32ef8` (igualdad), `e77bf6a` (UUIDs en registros), `4577113` (esta revisión).
- **Verificación ejecutada:** `flutter analyze` → **2 issues**, ambos `info` en archivo generado (`deprecated_member_use` en `app_localizations.dart:90-91`), sin errores ni warnings; los 3 `prefer_initializing_formals` de la corrida anterior quedaron silenciados con `analysis_options.yaml:10`. `flutter test` → **38 pruebas aprobadas**, re-ejecutado sobre el árbol indexado actual (sin tests nuevos).
- **Conclusión:** el código avanzó en las direcciones que las revisiones anteriores marcaron y el último árbol indexado cerró la alineación documental, `VisualDensityType.system`, `path`, `nullable-getter`, el lint de escapes y parte del circuito de errores y del descarte del borrador. Quedan abiertos: la duplicación del código 1014 que introdujo el mapeo de `StateError`, la lectura `watchSingle()` sin semilla de respaldo, `spacious` con ejes invertidos, guardar el borrador como modo siguiente, el descarte sin emisor en la UI ni test, `canRetryLastSync` derivado de `hasDraft`, el tercer FAB, diagnósticos sin procesadores registrados y `onUpgrade` vacío. Ninguno de los hallazgos de esta revisión es nuevo sin más: los que vienen de `002-01` y `003-02` se marcan como abiertos para que nada se pierda entre revisiones.

---

## 1. Flujo actual de punta a punta

**Arranque, composición y datos**

```
main() → bootstrap() → configureDependencyInjection() → App
  → MultiBlocProvider(getIt<AppThemeBloc>)                      [app/app.dart:16-22]
  → BlocBuilder<AppThemeBloc, AppThemeState>                     [app/app.dart:30]
  → MaterialApp.router(theme/darkTheme: light/dark(draftOrData)) [app/app.dart:32-43]
  → GoRouter(home '/', onboarding '/onboarding')                 [app/routing/app_router.dart:8-15]
  → HomePage                                                     [features/home/presentation/home_page.dart]

Caminos del tema
  Vista previa  FAB "+" → ChangeThemeEvent(shouldSync: false) → withDraft → draftOrData visible
  Guardado      FAB guardar → ChangeThemeEvent(shouldSync: true) → sequential → setTheme
                → Drift insertOnConflictUpdate (kThemeId) → SQLite → watchTheme()
                → SyncThemeEvent → withData (limpia draft y error)
  Error         catch → mapException → ErrorEvent → withError (conserva draft)
                → BlocListener de HomePage → SnackBar(messageFor(tag) + Reintentar)
                → RetryThemeSyncEvent → _syncTheme(draft)
  Descarte      RevertThemeEvent → _onRevertTheme → withoutDraft (sin emisor en la UI)
```

**Dónde vive cada pieza hoy**

```
lib/app/            composición (main, bootstrap, DI, router)
                    + theme/ completa: domain (entity, repos, 2 use cases),
                      data (tabla + modelo), presentation (BLoC + estado + eventos)
lib/core/           database (AppDatabase, conexión, migraciones onCreate/onUpgrade, schemas/)
                    utils (constants, diagnostics, error, generics, extensions)
                    l10n (ARB + generados + error_tag_l10n)
lib/features/       home/presentation/home_page.dart  (única feature fuera de app/)
```

**Qué se cerró desde la última revisión** (para que el lector sepa qué no hay que volver a examinar):

- La cascada de escrituras de `003-01` 2.1 sigue cerrada: todos los pipelines usan `sequential()` y no existe `_reverse()` (`app_theme_bloc.dart:30-53`).
- El suite rojo de `003-02` 2.3 se corrigió: el fake emite por el stream al escribir y las aserciones reflejan la semántica actual del draft (`test/features/theme/presentation/bloc/app_theme_bloc_test.dart:10-36`).
- `VisualDensityType` se movió de infrastructure a `domain/entities/theme.dart:46-67`, el primer paso que recomendaba `002-01` 2.5.
- Ya existe hook de `onUpgrade` (`core/database/migrations/on_upgrade.dart:5-7`), aunque vacío (hallazgo 2.6).
- La política de archivos generados se unificó: `lib/app/gen/assets.gen.dart` ahora se versiona, igual que `app_database.g.dart`, `injector.config.dart` y `app_localizations*.dart` (resuelve la pregunta 6 de `002-01`).
- El snapshot de esquema v1 existe (`lib/core/database/schemas/app_database/drift_schema_v1.json`) y `build.yaml:8` apunta al directorio correcto; la carpeta `drift_schemas/` de la raíz quedó vacía como residuo (hallazgo 2.7).

### 1.1 Hallazgos de revisiones anteriores: estado

| Hallazgo | Origen | Estado hoy |
|---|---|---|
| Cascada de escrituras (`restartable` + `_reverse`) | 002-01 2.4 / 003-01 2.1 | Cerrado |
| Suite roja por semántica del draft | 003-02 2.3 | Cerrado |
| `VisualDensityType` fuera de infrastructure | 002-01 2.5 | Parcial: movido y `system` eliminado; `spacious` sigue con ejes invertidos (2.5) |
| Ciclo dominio ↔ infraestructura | 002-01 2.5 | Abierto: el dominio sigue importando UI (2.5) |
| `canRetryLastSync` = "hay draft" | 003-02 2.1 | Abierto (2.4) |
| Vista previa → guardar persiste otro modo | 003-02 2.2 | Abierto (2.4) |
| `watchSingle` + `StateError` sin mapear | 002-01 2.7 | Parcial: `StateError` mapeado a `dbStateError` (1014), con colisión de código y sin semilla de respaldo (2.3) |
| Taxonomía de errores con un solo consumidor | 002-01 2.7 | Abierto (2.3) |
| Documentación describe otra app | 002-01 2.10, 003-01/003-02 | Cerrado el 20-12-2026: `docs/architecture.md` y `AGENTS.md` reescritos (2.1) |
| `onUpgrade` vacío, sin test de esquema | 002-01 fase 1 | Abierto (2.6) |

---

## 2. Hallazgos explicados

### 2.1 La documentación y las reglas describen otra app, y las reglas ya no describen dónde vive el código

**Resuelto el 20-12-2026.** `docs/architecture.md` y `AGENTS.md` se reescribieron al estado real (feature de tema en `app/theme`, excepción Drift acotada a `core/database/`, acceso permitido de `features/` a `app/theme` y a `app/di/injector.dart` solo para singletons de `core/`, taxonomía de errores, diagnósticos, casos de uso y desviaciones conocidas). Se tomó la opción A y la decisión 1 de la sección 5 queda cerrada: `app/theme` es el modelo definitivo. El texto siguiente queda como registro del hallazgo original.

**Qué pasaba al momento de la revisión (`e77bf6a`).** `docs/architecture.md` se declaraba fuente de verdad (`:3`) y `AGENTS.md` exigía corregirlo en el mismo cambio que lo contradiga. Desde `002-01` 2.1 la brecha creció. Lo que el documento decía y lo que había:

| Documento | Realidad en `HEAD e77bf6a` |
|---|---|
| §3:85-92 lista `features/theme/` con `presentation/cubit/{app_theme_cubit,app_theme_state}.dart` | `lib/app/theme/` completo: `domain/{entities,repositories,use_cases}`, `data/{models,repositories}`, `presentation/bloc/` |
| §4:101-105 registra `AppThemeCubit` recibiendo `ThemeRepository` | `AppThemeBloc` recibiendo dos use cases (`app/di/injector.config.dart:53-58`) |
| §6:117-121 describe `BaseDefaultState` y `dataLastOrDef` | No existen; hay `BaseState<T>` con `data`/`draft` (`core/utils/generics/base_state.dart:6-17`) |
| §3:80 menciona `core/generics/error_state.dart` | No existe; los errores son `AppException` sellada en `core/utils/error/` |
| §7:136-140 "no hay `onUpgrade`" | Hay hook vacío (`core/database/migrations/on_upgrade.dart:6`) |
| §10:163 "`test/` vacío" | Hay 3 archivos de test; `test/` ya no está vacío |
| No menciona diagnósticos, `mapException`, `ErrorTag`, use cases, `analyzer_kit`, ni `bloc_concurrency` | Todos existen y son centrales |

Y las reglas de `AGENTS.md` también quedaron desfasadas con la decisión de instalar la feature dentro de `app/`:

- `AGENTS.md` define `features/<feature>/` como el hogar del negocio y `app/` como "composition root; sin lógica de negocio". Hoy `app/theme/` contiene dominio, casos de uso, BLoC y estado: negocio completo dentro del composition root.
- La tabla de dirección de dependencias prohíbe `features → app` y `core → app`, y la excepción de Drift está escrita para `core → features/*/domain` o tablas. Pero `core/database/app_database.dart:5-6` importa `app/theme/data/models/theme_model.dart` y `app/theme/domain/entities/theme.dart`, y `core/database/migrations/on_create.dart:3` importa la entidad del dominio. Por la letra de las reglas, eso es `core → app`: prohibido. Por el espíritu (Drift necesita enumerar las tablas), es legítimo — pero la excepción no lo cubre tal como está escrita.
- `features/home/presentation/home_page.dart:3-6` importa `app/di/injector.dart` (get_it) y la presentación del tema: `features → app` también por la letra.

**Por qué importa.** Es la única obligación de `AGENTS.md` que lleva tres revisiones seguidas incumplida, y tiene un efecto multiplicador: un desarrollador que siga el documento crea la estructura anterior (un Cubit en `features/theme/`, un `ErrorState` eliminado, un `BaseDefaultState` inexistente). Además, sin reglas escritas sobre `app/theme`, cada feature nueva del roadmap tiene que adivinar si puede importar `app/di`, si su tabla puede vivirla `core/`, y si `core/` puede leer su dominio. Las reglas implícitas de hoy son: "todo lo del tema es alcanzable desde cualquier parte"; eso no escala.

**Opciones.**

- **A) Codificar la decisión tomada: actualizar `docs/architecture.md` y `AGENTS.md` al estado actual.** Reescribir §3, §4, §6, §7, §10 y el checklist; escribir la excepción Drift para tablas que vivan en `app/<feature>/`; definir si `features/` puede importar `app/di` (hoy lo hace `HomePage`) o si el acceso a servicios debe pasar por otra vía.
  - Costo: bajo (documentación).
  - Contrapartida: hay que mantenerlo; sin revisión periódica vuelve a divergir, como ya pasó tres veces.
- **B) Mover la feature a `features/theme/` y ajustar el documento al modelo de tres contenedores original.**
  - Costo: medio (mover ~15 archivos, actualizar imports y `build.yaml` implícitamente; los tests ya apuntan a `test/features/theme/`, lo que sugiere que el layout de tests esperaba esto).
  - Contrapartida: contradice la dirección en que el equipo viene trabajando desde `29ec240`; mover código otra vez tiene su propio costo de equivocarse.
- **C) Mover la feature a `core/settings/`** (la recomendación original de `002-01` pregunta 1).
  - Costo: medio.
  - Contrapartida: convierte una feature de producto en infraestructura compartida; hoy nadie más la consume y el roadmap la trata como feature.

**Recomendación: A, con las reglas escritas en el mismo cambio.** El criterio: la decisión de ubicación ya está tomada de facto por el historial de commits y por el layout de tests; lo único que faltaba era que los documentos la dijeran. **Aplicada el 20-12-2026.** B sigue en pie solo si el equipo decide volver al modelo de tres contenedores — es una decisión de equipo, no técnica — pero ya no está abierta. Lo que no es opcional es escribir la regla de acceso: mientras `HomePage` pueda hacer `getIt<Diagnostics>()`, el grafo de dependencias no sirve como mapa (hoy queda acotada por escrito en `AGENTS.md` y `docs/architecture.md` §2).

---

### 2.2 El subsistema de diagnósticos está completo por fuera y no registra nada por dentro

**Qué pasa hoy.** Existe una fachada `Diagnostics` (`core/utils/diagnostics/diagnostics.dart:8-22`), un servicio con bucle serial (`diagnostics_service.dart:8-33`, `diagnostics_loop.dart:6-33`), un factory de registros (`diagnostics_record_factory.dart:6-45`) y dos procesadores: `ConsoleLogsProcessor` (`processors/console_logs_processor.dart:6-15`) y `ReportsProcessor` (`processors/reports_processor.dart:4-13`), este último con sus archivos auxiliares vacíos (`report_buffer.dart`, `report_file_manager.dart`, `report_sender.dart`, `diagnostics_sanitizer.dart`, todos de 1-2 líneas). El mecanismo del fallo silencioso:

- `DiagnosticsService._processors` arranca vacío (`diagnostics_service.dart:12`) y `addProcessor` (`:31-32`) **no se llama desde ningún lugar del proyecto** (verificado por búsqueda en `lib/` y `test/`). El generador de DI solo registra `DiagnosticsService`, `DiagnosticsRecordFactory`, `Diagnostics` y el resto (`injector.config.dart:39-64`): ningún procesador.
- Por lo tanto cada `Diagnostics.log(...)` crea un registro y lo despacha a un `_handle` que recorre una lista vacía (`diagnostics_service.dart:18-26`): el registro se descarta. El único consumidor hoy es `getIt<Diagnostics>().log('HomePage')` en `home_page.dart:20`, que corre en cada `build` — con `StackTrace.current` y `Uuid()` por reconstrucción.
- Además, `Diagnostics.error(AppException)` (`diagnostics.dart:21`) no se llama nunca, y si se llamara el registro saldría con nivel `info`: `DiagnosticsRecord.level` defaulta a `DiagnosticLevel.info` (`diagnostics_record.dart:22`) y `DiagnosticsRecordFactory.exception()` no lo cambia (`diagnostics_record_factory.dart:23-35`).
- El filtro de producción lee la fuente equivocada: `ConsoleLogsProcessor` decide con `Platform.environment['FLAVOR'] == 'prod'` (`console_logs_processor.dart:10`). El flavor de ReForge es un concepto de build (`android/app/build.gradle.kts:30` `flavorDimensions += "dev"`, `pubspec.yaml:49` `default-flavor: dev`), no una variable de entorno del proceso; en móviles `Platform.environment` está prácticamente vacío, así que el corte nunca se activa y el log de consola correría incluso en prod si el procesador estuviera registrado.
- El registro es mutable y sin igualdad (`diagnostics_record.dart:5-13`: campos `String uuid; String message; ...` no `final`, sin `Equatable`), contra la convención declarada del proyecto ("clases `final` inmutables", `docs/architecture.md:18`).
- Menores del mismo subsistema: `_fixedStackTrace` asume al menos dos líneas de stack y su regex termina devolviendo `archivo:línea`, no el nombre de la función (`diagnostics_record_factory.dart:37-44`; los escapes innecesarios del lint `unnecessary_string_escapes` ya se corrigieron, pero el resultado sigue siendo `archivo:línea`); `toJson()` usa `compute` con un closure que captura `this` (`diagnostics_record.dart:26`) — el SDK documenta que la captura debe ser enviable entre isolates (Flutter 3.50.3, `foundation/isolates.dart:71-77`), hoy lo es porque todos los campos son primitivos, pero cualquier valor no enviable en `data` lo rompe en runtime; `Uuid()` se instancia en cada llamada (`diagnostics_record_factory.dart:14,28`); `DiagnosticsLoop.record` no protege contra `add` después de `stop()` (`diagnostics_loop.dart:17,29-32`), aunque `stop()` hoy no se llama.

**Por qué importa.** El subsistema da la impresión de estar operativo —está en el DI, se llama desde la UI y tiene procesadores— pero no guarda ni muestra nada. Si alguien lo confiara para diagnosticar fallos en producción (su razón de ser), descubriría el vacío en el peor momento. El nivel `info` en los errores y el filtro de flavor roto son los dos defectos que sobrevivirían a "registrar los procesadores" sin mirar más.

**Opciones.**

- **A) Cablear el subsistema en un cambio acotado:** registrar los procesadores en el servicio (o en un `@InjectableInit` propio), fijar `level: DiagnosticLevel.error` en `exception()`, leer el flavor de una fuente real (una constante de build generada por flavor, no de `Platform.environment`), y mover la llamada de `HomePage` fuera de `build` (o quitarla).
  - Costo: bajo-medio (un mecanismo de registro de procesadores, un par de líneas en factory y processor, un test).
  - Contrapartida: obliga a decidir ya qué procesadores entran en producción; `ReportsProcessor` está vacío, así que la respuesta probable es registrar solo `ConsoleLogsProcessor` en dev.
- **B) Dejar el subsistema sin registrar y documentarlo como scaffolding** (como ya hacen los TODO del 12-12).
  - Costo: cero.
  - Contrapartida: `home_page.dart:20` sigue pagando el costo de crear registros que se descartan en cada rebuild, y la próxima persona que toque diagnósticos tendrá que reconstruir este hallazgo.
- **C) Quitar la llamada de `HomePage` y mantener el resto congelado hasta que `ReportsProcessor` tenga propósito definido.**
  - Costo: bajo.
  - Contrapartida: deja el defecto del nivel y del flavor intacto para el día que se encienda.

**Recomendación: A, empezando por los dos defectos que son bugs y no trabajo pendiente (nivel del registro y fuente del flavor).** El criterio: un subsistema de observabilidad que descarta en silencio es peor que no tenerlo, porque genera confianza. B solo si el equipo decide que diagnósticos queda explícitamente congelado hasta la fase de reportes. La decisión sobre qué hace `ReportsProcessor` (¿a dónde se envían los reportes?) es de producto y está en la sección 5.

---

### 2.3 La taxonomía de errores cubre una sola escritura y diagnostica mal el caso "falta la fila"

**Qué pasa hoy.** La infraestructura es la mejor resuelta del proyecto —`AppException` sellada con `code`/`tag` (`core/utils/error/exceptions/app_exception.dart:10-37`), `mapException` con mapeo verificado contra drift 2.35.4 (`exception_mapper.dart:11-185`; `DriftWrappedException`, `InvalidDataException` y `CouldNotRollBackException` existen en `drift-2.35.4/lib/src/runtime/exceptions.dart:4,25,53`), 27 `ErrorTag` con mensajes exhaustivos en dos idiomas (`error_tag_l10n.dart:9-39`, test que recorre todos los tags en ambos locales)— pero el circuito tiene huecos heredados de `002-01` 2.7 y un avance parcial con un defecto nuevo:

- **Avance parcial: `StateError` ya está mapeado, con colisión de código.** El árbol indexado agregó la rama `if (error is StateError)` → `DatabaseException(code: 1014, tag: ErrorTag.dbStateError)` (`exception_mapper.dart:48-55`), con `ErrorTag.dbStateError` en `error_tag.dart:23`, claves `errorDbStateError` en ambos ARB y caso en `error_tag_l10n.dart:37`. Tres problemas: `1014` ya lo usa `dbNotADb` para el result code 26 (`exception_mapper.dart:173`), así que dos tags distintos comparten código y el diagnóstico pierde unicidad; la rama atrapa cualquier `StateError` del proyecto, no solo el de drift, y lo etiqueta como error de base de datos; y ningún test cubre la rama nueva (la suite sigue en 38).
- **Lectura frágil.** `watchTheme()` sigue usando `watchSingle()` (`theme_repository_impl.dart:17-21`). Si la consulta no devuelve exactamente una fila, drift lanza `StateError('Expected exactly one element, but got N')` (`drift-2.35.4/lib/src/utils/single_transformer.dart:18,41`); antes caía en `UnknownException` 9001 (`exception_mapper.dart:151-156`), ahora se muestra "La operación de la base de datos falló." (`app_es.arb:18`). El mensaje mejoró, pero no hay `watchSingleOrNull()` ni semilla de respaldo: la lectura sigue fallando donde debería recuperarse.
- **Un solo consumidor.** `mapException` solo se usa en `AppThemeBloc` (`app_theme_bloc.dart:27,136`) y `messageFor` solo en `HomePage` (`home_page.dart:34`). No hay `runZonedGuarded`, `FlutterError.onError` ni `PlatformDispatcher.instance.onError` en el arranque (`main.dart:6-9`, `bootstrap.dart:4-11`): cualquier error fuera de esa escritura de tema no pasa por la taxonomía.
- **Decoración muerta.** `code` se escribe pero solo se lee en tests; `ErrorTag.framework` tiene mensaje pero ningún mapeo lo produce (`error_tag.dart:28`, sin consumidor en `exception_mapper.dart`).
- **La UI de error vive en una feature.** El `BlocListener` con SnackBar está en `HomePage` (`home_page.dart:21-43`); la próxima pantalla que escriba tendrá que copiarlo o perder el aviso. Y `BaseState.copyWith` no puede limpiar el error (`base_state.dart:59-64` usa `error ?? this.error`); solo `withData`/`withDraft`/`withoutDraft` lo limpian.

**Por qué importa.** La inversión en errores tipados no rinde si el resto de los errores del proyecto no pasa por ella. El caso "falta la fila" es el más probable en una base de una sola fila sembrada por `onCreate` (si alguien borra la fila o el seed falla): se muestra un mensaje que ahora nombra a la base de datos pero sigue sin recuperar la app, y el código duplicado 1014 manda al equipo a buscar un fallo donde no está.

**Opciones.**

- **A) Cerrar el circuito:** lectura tolerante (`watchSingleOrNull()` + semilla del dominio si falta la fila), mapeo explícito de `StateError` a un tag de datos con código único, y un presentador global en `app/` que escuche errores y decida SnackBar/acción.
  - Costo: medio (una pieza nueva en `app/` y ajustes en repositorio y mapper).
  - Contrapartida: el presentador global necesita una convención de "error activo" para no duplicar avisos.
- **B) Solo corregir lectura y mapper** (`watchSingleOrNull` + rama para `StateError` con código único, test y alcance acotado a drift si se quiere precisión).
  - Costo: bajo.
  - Contrapartida: los errores de futuras pantallas siguen sin canal y cada una inventa su SnackBar.
- **C) Decidir el destino de `code` y `framework`** (registrarlos en los diagnósticos del 2.2 o eliminarlos) como parte de A o B.
  - Costo: bajo.
  - Contrapartida: ninguna; es una decisión de observabilidad que se resuelve junto con el mecanismo de diagnóstico.

**Recomendación: B ahora, completando lo que el avance dejó a medias.** El criterio es el de `002-01` 2.7: la lectura tolerante y el mapeo de `StateError` protegen el único camino de escritura que existe. Antes de seguir: corregir la colisión 1014 (`dbStateError` necesita código propio), cubrir la rama con un test y agregar `watchSingleOrNull` + semilla. El presentador global se justifica con la segunda feature del roadmap, que el inventario garantiza. `code` y `framework` se resuelven en la sección 5 junto con la pregunta de telemetría.

---

### 2.4 `draft` es la fuente de lo mostrado; el descarte existe en el BLoC pero no en la UI, y guardar no lo promueve

**Qué pasa hoy.** El modelo de estado es coherente y conviene describirlo antes de señalar sus huecos: `draftOrData` (`core/utils/generics/base_state.dart:17`) es la fuente del tema que se pinta en `app/app.dart:32` y en `home_page.dart:19`; un `SyncThemeEvent` proveniente de la base promueve el borrador a `data` y lo limpia (`app_theme_bloc.dart:140-149` + `base_state.dart:25-31`). Es decir: el borrador es el valor pendiente/mostrado y `data` es el último valor confirmado. Ese diseño se sostiene. Lo que queda de su ciclo de vida:

- **El descarte existe en el BLoC pero no tiene emisor en la UI ni test.** El árbol indexado agregó `RevertThemeEvent` (`app_theme_event.dart:18`), su handler `_onRevertTheme` (`app_theme_bloc.dart:50-53,64-73`) y `BaseState.withoutDraft()` (`base_state.dart:43-49`), que limpia `draft` y `error` conservando `data`. El handler funciona, pero **no hay ningún `add(RevertThemeEvent())` en `lib/` ni en `test/`**: el usuario todavía no puede volver al valor guardado desde la interfaz y el camino no está probado. Nota: la versión anterior de esta revisión mencionaba `RevertThemeSyncEvent` como declarado en `app_theme_event.dart:19`; ese evento nunca existió (la línea 19 de `HEAD` era `RetryThemeSyncEvent`). El evento real ahora es `RevertThemeEvent`. Sigue siendo cierto que `withData()` sin argumento **no limpia el draft** (`base_state.dart:28`: `draft: data != null ? null : draft`); `withoutDraft()` lo resuelve explícitamente.
- **Guardar no promueve el borrador.** El FAB de guardar calcula el modo siguiente desde lo que se ve (`home_page.dart:68-82`: `theme = draftOrData`, `mode = siguiente(theme.themeMode)`, `ChangeThemeEvent(theme.copyWith(themeMode: mode), shouldSync: true)`). Si hay borrador visible, se persiste el modo siguiente al borrador, no el borrador. El defecto exacto que describía `003-02` 2.2 con su prueba determinista (`A SHOWN: light -> NEXT: dark; A WRITES: [dark]`).
- **Previsualizar borra el error sin resolverlo.** `withDraft` limpia `error` (`base_state.dart:51-57`) pero conserva el draft; `withError` conserva el draft (`:33-41`). Tras un guardado fallido, si el usuario previsualiza otro valor, el aviso desaparece y el reintento queda armado apuntando al borrador nuevo: la UI pierde la señal de que hubo un fallo.
- **`canRetryLastSync => state.themeState.hasDraft`** (`app_theme_bloc.dart:56`) se infiere del borrador, no de una escritura fallida, así que cualquier error ofrece "Reintentar" (`home_page.dart:35-40`) y el reintento persiste el borrador vigente (`_onRetryThemeSync`, `:104-113`). En el modelo descrito eso es intencional cuando el fallo vino del guardado; el defecto es que no distingue "pendiente" de "falló".
- El tercer FAB de demostración sigue ahí (`home_page.dart:84-100`): texto hardcoded `'Some Error'` (`:91`), icono `Icons.save` duplicado del FAB anterior (`:99`) y un `RetryThemeSyncEvent` que dispara sin que haya fallado nada.

**Por qué importa.** Es el defecto de producto más visible: la interfaz muestra un tema y se guarda otro. Y sin descarte expuesto, un borrador solo se puede abandonar sobrescribiéndolo con otra vista previa o cerrando la app; el usuario no tiene un camino explícito de vuelta. Con 15 áreas funcionales en el roadmap, el patrón "la UI calcula el valor y el BLoC lo persiste" se replica en cada pantalla de preferencias.

**Opciones.**

- **A) Completar el ciclo del borrador:** un evento "guardar lo pendiente" que promueva el draft sin que la UI calcule el valor; exponer `RevertThemeEvent` en la UI y cubrirlo con test (el handler ya usa `withoutDraft()`, que limpia draft y error); y atar la disponibilidad del reintento a una escritura fallida, no a `hasDraft`.
  - Costo: bajo-medio (un evento nuevo, un botón, quitar el cálculo de los FAB, un test por camino).
  - Contrapartida: hay que definir qué hace "guardar" si no hay borrador (¿no-op?) y si el descarte debe estar visible solo cuando hay borrador.
- **B) Eliminar la vista previa** y dejar un solo camino de guardado (recomendación original de `003-02` 2.2-B).
  - Costo: bajo.
  - Contrapartida: contradice la decisión de conservar la previsualización; ya no aplica.
- **C) Mantener el estado actual** y fijar la semántica con tests.
  - Costo: cero.
  - Contrapartida: convierte en comportamiento esperado justo el defecto; la suite dejaría de fallar, no el problema.

**Recomendación: A.** El criterio: la previsualización se conserva por decisión de producto, y el borrador ya es la fuente de lo mostrado; el handler de descarte ya está, así que falta la mitad que lo cierra (exponerlo y promover el borrador al guardar). B queda descartada. El tercer FAB debe desaparecer en cualquier opción: genera reintentos artificiales y textos no localizados.

---

### 2.5 `spacious` sigue mezclando ejes, y el dominio sigue dependiendo de UI

**Qué pasa hoy.** Heredado de `002-01` 2.5, verificado contra `material_ui` 1.13.0:

- **`system` quedó resuelto al eliminarse.** El árbol indexado lo sacó del enum (`app/theme/domain/entities/theme.dart:46-55`), cambió el valor por defecto a `VisualDensityType.standard` (`:16`) y el `orElse` de `fromDensity` a `standard` (`:61-65`); el seed (`on_create.dart:15-17`) ya sembraba `fromDensity(kThemeVisualDensity)` con `kThemeVisualDensity = VisualDensity.standard` (`core/utils/constants/theme.dart:6`), así que ahora entidad, seed y fallback coinciden. Queda una advertencia de compatibilidad: `ThemeTable.flexSchemeVisualDensity` se persiste con `textEnum<VisualDensityType>()` (`theme_model.dart:15`) y `schemaVersion` sigue en 1 con `schemaUpgrade` vacío; si alguna fila guardada tuviera `"system"` de una versión anterior, al leerla el enum ya no lo reconoce y no hay migración que la rescate.
- `spacious` sigue combinando `horizontal: VisualDensity.maximumDensity` con `vertical: VisualDensity.minimumDensity` (`theme.dart:50-55`). En `material_ui` 1.13.0 esos valores son `4.0` y `-4.0` (`lib/src/theme_data.dart:3317,3320`; idénticos en 1.11.1): la densidad resultante es más ancha en horizontal y más apretada en vertical. No es "espaciosa" en ningún eje de forma coherente.
- El dominio importa UI: `theme.dart:2-3` trae `flex_color_scheme` y `material_ui` (`ThemeMode`, `VisualDensity`). La desviación registrada en `docs/architecture.md` §11 sigue vigente; `VisualDensityType` ya vive en dominio (avance hacia la corrección).
- Además, el formato persistido depende de los nombres de enum de terceros (`textEnum<ThemeMode>()`, `textEnum<FlexScheme>()`, `theme_model.dart:11-15`): un renombre en `flex_color_scheme` vuelve ilegibles las filas guardadas.

**Por qué importa.** Mientras el dominio importe UI e infraestructura no se puede usar desde un isolate, un script o un test de mantenimiento sin arrastrar Flutter. `spacious` es un defecto concreto y persistido como texto: un usuario que elija "espacioso" obtiene lo contrario en vertical. Y como el formato guardado son nombres de enums ajenos, un breaking change de UI se convierte en una migración de datos; quitar `system` sin migración ya demuestra ese riesgo.

**Opciones.**

- **A) Enum propio en dominio sin Flutter, más mapper en presentación** (opción A de `002-01` 2.5): `VisualDensityType` sin `VisualDensity`, y enums propios con código estable para `ThemeMode`/`FlexScheme` con valor persistido.
  - Costo: medio-alto (mapper, cambio de formato persistido, seed, tests).
  - Contrapartida: una capa de traducción más y una migración si ya hay instalaciones con datos.
- **B) Corregir solo los valores de densidad:** eliminar o corregir `spacious` con densidades coherentes en ambos ejes (la mitad de `system` ya está hecha), y decidir si hace falta tolerar filas con `"system"` o si no hay datos instalados.
  - Costo: bajo.
  - Contrapartida: el dominio sigue dependiendo de Flutter y `flex_color_scheme`; el formato persistido sigue atado a nombres de terceros.
- **C) Documentarlo como desviación y seguir** (estado actual de `docs/architecture.md` §11).
  - Costo: cero.
  - Contrapartida: el patrón se copia en cada modelo nuevo del roadmap.

**Recomendación: terminar B ahora, A cuando exista un segundo consumidor de `ThemeEntity` fuera de la UI o la primera instalación con datos que importen.** El criterio es el de `002-01` 2.5: B elimina los defectos concretos con poco trabajo; A se justifica cuando el formato persistido deba sobrevivir a un cambio de `flex_color_scheme`. Falta corregir `spacious` y añadir un test de `fromDensity`/`VisualDensityType`; si existieran datos con `"system"`, el primer paso es decidir tolerancia o migración (con `schemaVersion` y `onUpgrade`, ver 2.6).

---

### 2.6 El hook de migración existe pero está vacío, y no hay ningún test de esquema

**Qué pasa hoy.** `AppDatabase` tiene `schemaVersion => 1` (`app_database.dart:19`) y un `MigrationStrategy` con `onCreate: schemaCreate` y `onUpgrade: schemaUpgrade` (`:22-25`). `schemaCreate` crea las tablas y siembra la fila única (`migrations/on_create.dart:7-23`); `schemaUpgrade` es un cuerpo vacío (`migrations/on_upgrade.dart:6`). Verificado contra drift 2.35.4: los typedefs aceptan closures `Future` (`drift-2.35.4/lib/src/runtime/query_builder/migration.dart:4,10`), así que la forma es correcta; el contenido es el problema. No hay `beforeOpen` con `PRAGMA foreign_keys = ON`, y no hay test de esquema ni de migración: el snapshot v1 existe (`lib/core/database/schemas/app_database/drift_schema_v1.json`) pero nada lo compara con lo que la app realmente crea.

**Por qué importa.** El día que se agregue una columna y se suba `schemaVersion`, el `onUpgrade` vacío dejará la base con el esquema viejo sin error visible: el nuevo código consultará columnas que no existen y fallará en runtime, en campo, sin test que lo hubiera detectado. Es el único hallazgo de esta revisión que toca lo irrecuperable: la base tiene una sola fila y no hay backup.

**Opciones.**

- **A) Test de esquema con `NativeDatabase.memory()`** que abra, siembre, escriba y observe el stream real, más una prueba de migración simulada (snapshot v1 → versión nueva) cuando llegue el primer cambio de esquema.
  - Costo: bajo-medio.
  - Contrapartida: los tests de migración exigen mantener snapshots por versión; el mecanismo ya existe en `drift_dev`.
- **B) Dejar el hook vacío hasta el primer cambio real de esquema.**
  - Costo: cero hoy.
  - Contrapartida: el primer cambio de esquema se hará sin red, justo cuando más importa.
- **C) Escribir ahora la plantilla de `onUpgrade`** (versión → lista de pasos, con `beforeOpen` y llaves foráneas) para que el primer cambio sea rellenar, no diseñar.
  - Costo: bajo.
  - Contrapartida: código muerto hasta el primer bump; aceptable si va con el test de A.

**Recomendación: A ahora, C en el mismo cambio que el primer bump.** El criterio es el de `002-01` fase 1: es la única fase que protege algo que no se puede recuperar. La revisión `003-01` 2.3 ya lo dijo: un `onUpgrade` vacío sí exige base real para probarse; el fake no cubre este camino.

---

### 2.7 Higiene: dependencias muertas, código muerto y configuración residual

**Qué pasa hoy.** Heredado de `002-01` 3.3-3.4, más lo nuevo:

- **Dependencias declaradas y sin usar** (verificado por búsqueda en `lib/` y `test/`): `flutter_svg` (`pubspec.yaml:21`), `stream_transform` (`:30`) y `drift_flutter` (`:26`), que no se importa en ninguna parte: la conexión usa `drift/native.dart` y `sqlite3` directamente (`connection.dart:1-5`). `cupertino_icons` y `json_annotation` también estaban declaradas sin uso en `e77bf6a`, pero se eliminaron en `4577113`, el mismo commit que agregó esta revisión; el `pubspec` actual ya no las tiene.
- **Dependencia `path` declarada (resuelto).** `pubspec.yaml:34` ya declara `path: ^1.9.1`; `connection.dart:5` la importa sin `ignore_for_file: depend_on_referenced_packages`, que se eliminó.
- **Configuración residual:** `drift_schemas/` vacío en la raíz (residuo de una generación previa; el directorio real es `lib/core/database/schemas/`, `build.yaml:8`); `assets/` vacío pero declarado (`pubspec.yaml:50-51`) con un `assets.gen.dart` que genera una clase vacía; `l10n_unstranslated.json` es `{}` y está versionado (aceptable si se quiere como barrera, documentarlo).
- **Código muerto:** `RevertThemeEvent` (`app_theme_event.dart:18`) tiene handler pero ningún llamador en `lib/` ni en `test/` (ver 2.4); `AppThemeState.withTheme` (`app_theme_state.dart:16-18`) sin llamadores; `BaseState.hasData` (`base_state.dart:21`) es siempre `true` en los usos actuales (`BaseState<ThemeEntity>` con `data` no nullable); `RouterObserver` (`app/routing/observer/router_observer.dart:1`) es una clase vacía sin referencia; `Diagnostics.error()` sin consumidor (ver 2.2); claves ARB `hello` y `dismiss` sin uso en ambos idiomas.
- **Textos hardcodeados fuera de ARB:** `'Home'` (`home_page.dart:46`) y `'Some Error'` (`:91`), contra la regla de `AGENTS.md` ("textos nuevos en `app_en.arb` y `app_es.arb`").
- **Inconsistencias de estilo ya señaladas:** cinco constructores llamados `new` (`app.dart:26`, `home_page.dart:12`, `app_theme_bloc.dart:20`, `theme_model.dart:30`, `diagnostics_record.dart:15`); `ErrorEvent.error` es un campo mutable no `final` (`app_theme_event.dart:23`) y su handler no comprueba `emit.isDone` como los demás (`app_theme_bloc.dart:91-102`); el nuevo `_onRevertTheme` se declara `void ... async` sin ningún `await` (`:64-73`) y tampoco comprueba `emit.isDone`; `.idea/` sigue versionado (16 archivos en `git ls-files`) aunque `.gitignore` lo ignora.
- **Lints y localización (parcialmente resuelto):** `l10n.yaml:5` ahora define `nullable-getter: false`, de modo que `context.t` usa `AppLocalizations.of(this)` sin `!` (`build_context.dart:5`); `analysis_options.yaml:10` silencia `prefer_initializing_formals` (3 `info` en la corrida anterior) en vez de corregir los constructores; los escapes de `diagnostics_record_factory.dart:41-42` ya no disparan `unnecessary_string_escapes`. Quedan los dos `deprecated_member_use` de `app_localizations.dart:90-91` (`GlobalMaterialLocalizations`/`GlobalCupertinoLocalizations` del generador), ruido conocido en archivo generado.

**Por qué importa.** Cada elemento suelto es menor; juntos normalizan la idea de que "luego se limpia". Las dependencias muertas son las más caras: `drift_flutter` y `stream_transform` sugieren intenciones que el código no toma, y confundirán a quien lea el `pubspec` buscando cómo se accede a la base.

**Opciones.**

- **A) Un cambio de higiene único:** quitar las tres dependencias sin uso, borrar `drift_schemas/` raíz, eliminar el código muerto listado, mover los dos textos a ARB, corregir `ErrorEvent.error`/handlers inconsistentes y decidir si `.idea/` sale del índice (`git rm -r --cached .idea/`).
  - Costo: bajo, sin riesgo de comportamiento.
  - Contrapartida: ninguna relevante; conviene que sea un commit aparte para no mezclarlo con cambios de comportamiento.
- **B) Ir limpiando pieza por pieza en cada cambio.**
  - Costo: cero ahora.
  - Contrapartida: el ruido persiste y las dependencias muertas se propagan a las siguientes features.

**Recomendación: A como commit independiente.** El criterio: no toca comportamiento, así que su riesgo es casi nulo y su valor es que el próximo `build_runner` y el próximo `pub get` empiecen desde un árbol limpio. `path` y `nullable-getter: false` ya están resueltos en el árbol indexado.

---

## 3. Riesgos transversales

- **Tests y CI.** No existe `.github/`: `flutter analyze` y `flutter test` se ejecutan a mano. La suite actual cubre bien el mapper de errores (19+ casos, incluyendo códigos SQLite extendidos), la exhaustividad de los tags en ambos locales y cuatro caminos del BLoC del tema, pero no cubre: el repositorio contra una base real, el seed de `onCreate`, el camino preview→guardar de `003-02` 2.2, ni nada de diagnósticos. Tampoco cubre las ramas nuevas del árbol indexado: el mapeo de `StateError` y el handler de `RevertThemeEvent`. La última corrida fue sobre el árbol indexado: 38 pruebas en verde; `flutter analyze` → 2 `info` (solo los `deprecated_member_use` del generador de l10n).
- **Datos.** Una sola fila de tema, sin backup ni historial (`theme_repository_impl.dart:24-39`, `insertOnConflictUpdate` sobre `kThemeId`). Los defectos 2.4 (guardar otro modo, descarte sin emisor en UI) y 2.6 (migración sin probar) escriben o leen sobre esa fila sin red; quitar `VisualDensityType.system` del enum persistido sin subir `schemaVersion` ni tocar `onUpgrade` agrega el mismo riesgo de formato (2.5). El snapshot v1 es la línea base y está en el directorio correcto.
- **Configuración y builds.** El flavor se define en build (`android/app/build.gradle.kts:30`, `pubspec.yaml:49`) pero el código que debería respetarlo lee `Platform.environment` (2.2). Los archivos generados ahora se versionan de forma unificada (bien), `l10n.yaml` ya fija `nullable-getter: false`, y `analysis_options.yaml:10` silencia `prefer_initializing_formals` en vez de corregirlo; `app_localizations*.dart` sigue referenciando APIs deprecadas del generador de l10n (2 `info`): o se actualiza la herramienta que lo genera o queda como ruido documentado.
- **Reglas del proyecto.** Del checklist de `AGENTS.md`: falla "Cambios de `schemaVersion` incluyen `onUpgrade`" en espíritu (el hook existe pero vacío, 2.6); falla "Tests nuevos ejercitan la feature por su interfaz pública" en cobertura (el BLoC sí, el repositorio, el seed y las ramas nuevas no); la dirección de dependencias ya está documentada según el código real (2.1 resuelto); la regla "Si el código contradice `docs/architecture.md`, actualizar el documento en el mismo cambio" quedó satisfecha con la reescritura del 20-12, y esta segunda revisión volvió a sincronizar §11 con el árbol indexado.
- **Documentación.** `docs/architecture.md` y `AGENTS.md` ya describen la estructura, los subsistemas y las reglas reales; queda pendiente mantenerlos al día con cada cambio de comportamiento (la fila de desviaciones de §11 se actualizó en esta revisión).

---

## 4. Hoja de ruta

Ordenada por costo de equivocarse, no por gravedad percibida.

| Fase | Objetivo | Decisión que requiere | Costo | Riesgo si no se hace |
|---|---|---|---|---|
| **1 · Codificar la estructura** | Actualizar `docs/architecture.md` y las reglas de `AGENTS.md` al estado real (theme en `app/`, excepción Drift, acceso a DI, subsistemas nuevos) — **hecho el 20-12-2026**; §11 resincronizado en la segunda revisión | Ninguna: `app/theme` es el modelo definitivo | Bajo | Cada feature nueva del roadmap elige mal su ubicación; las reglas y el código se separan otra vez |
| **2 · Proteger los datos** | Test de esquema con base en memoria; plantilla de `onUpgrade` + `beforeOpen` antes del primer bump; tolerancia o migración para el `"system"` eliminado; suite en verde (hecho: 38 pruebas) | Ninguna | Bajo-medio | La primera migración abre contra un esquema viejo y falla en campo, sobre la única fila que existe |
| **3 · Un solo camino de escritura del tema** | Guardar promueve el borrador; exponer en la UI y probar el descarte (`RevertThemeEvent` + `withoutDraft()` ya existen en el BLoC); reintento atado a un fallo, no a `hasDraft`; quitar el tercer FAB | Ninguna: la previsualización se conserva (resuelta 20-12); queda definir dónde se expone el descarte | Bajo | Se persiste un tema distinto al mostrado; no hay forma explícita de volver al valor guardado desde la interfaz |
| **4 · Cerrar el circuito de errores** | `watchSingleOrNull` + semilla de respaldo; `StateError` ya mapeado pero corregir la colisión 1014 y cubrirlo con test; decidir `code`/`framework`; presentador global cuando haya segunda pantalla | ¿UX de error global o por pantalla? ¿`code` para logs/telemetría? | Bajo-medio | Fallos silenciosos y diagnósticos equivocados que se replican en cada feature |
| **5 · Encender los diagnósticos** | Registrar procesadores; `level: error` en excepciones; flavor desde fuente real de build; sacar `log('HomePage')` de `build`; revisar `_fixedStackTrace` | ¿Qué hace `ReportsProcessor` y a dónde van los reportes? | Bajo-medio | El subsistema finge registrar y no registra; el log de consola correría en prod |
| **6 · Higiene** | Commit independiente: quitar las 3 dependencias muertas restantes, eliminar código muerto y textos hardcoded, corregir `ErrorEvent`/handlers, sacar `drift_schemas/` raíz; `path` y `nullable-getter` ya resueltos | Ninguna | Bajo | Ruido permanente que se normaliza y se propaga |

**Secuencia sugerida:** 1 → 2 → 3 → 4 → 5 → 6. La 1 va primera porque decide dónde quedan los archivos que las demás tocan y porque es obligación vigente de `AGENTS.md` (hecha); la 2 es la única que protege lo irrecuperable; la 3 ya no espera una decisión de producto (la previsualización se conserva, el handler de descarte existe) y solo necesita exponer el descarte en la UI y corregir guardado/reintento; la 4 y la 5 son independientes entre sí y pueden ir en cualquier orden relativo; la 6 se intercala cuando libre un hueco.

---

## 5. Decisiones abiertas

Requieren criterio de producto o de equipo; no se resuelven en esta revisión.

**Resueltas en la corrección (20-12-2026):** la previsualización se conserva, y el borrador es el valor mostrado y el destino natural del reintento (decisiones 2 y 3 de la versión original); por eso la recomendación de 2.4 pasó a "A" (completar el ciclo: guardar promueve el borrador y el descarte vuelve a `data`). Queda abierto cómo se expone el descarte y qué limpia. También queda tomada la decisión 1 de la versión original: `app/theme` es el modelo definitivo y `docs/architecture.md`/`AGENTS.md` ya lo describen.

1. **¿Se conserva el tercer FAB de demostración?** Genera reintentos artificiales y textos no localizados; con la semántica actual ya no es inofensivo. Heredada de `003-02` pregunta 3.
2. **¿La UX de error es global o por pantalla? ¿Se conserva `code` (y `ErrorTag.framework`) para logs y telemetría, o se eliminan?** Define el alcance de 2.3 y la conexión con los diagnósticos. Heredada de `002-01` pregunta 4.
3. **¿`material_ui` es la regla permanente de widgets y `ThemeData`?** Si lo es, debe quedar escrito junto con la implicación de no importar `package:flutter/material.dart`; el generador de l10n todavía referencia las versiones deprecadas de Flutter (2.7). Heredada de `002-01` pregunta 5.
4. **¿Qué debe hacer `ReportsProcessor`: qué contiene un reporte, cuándo se voltea el buffer y a quién se le envía?** Sin esto, 2.2-A (encender diagnósticos) solo puede registrar la mitad de consola. Nuevo: los archivos `report_buffer`, `report_file_manager` y `report_sender` existen como placeholder y su propósito no está escrito en ninguna parte.
5. **¿Dónde se expone el descarte y qué limpia?** El handler `RevertThemeEvent` → `withoutDraft()` ya limpia draft y error y conserva `data` (`app_theme_bloc.dart:64-73`, `base_state.dart:43-49`), pero no tiene emisor en la UI. Falta decidir si el botón es explícito en la pantalla de tema, si se muestra solo cuando hay borrador y si debe cancelar el reintento pendiente (2.4-A).


---

## 6. Correcciones aplicadas (20-12-2026 09:50 y 10:20)

Verificación sobre `HEAD 4577113` al 09:50: `flutter analyze` → 7 `info`, `flutter test` → 38 en verde. Cambios respecto de la versión original de este documento:

- **2.4 reformulado.** El borrador no es un defecto por sí mismo: es la fuente de lo mostrado (`draftOrData`) y `SyncThemeEvent` lo promueve a `data`. Lo que faltaba era el descarte y que guardar promueva el borrador. La recomendación pasó de "B si no hay requisito escrito" a **A**, con la previsualización conservada por decisión de producto del 20-12. (Corrección del 10:20: la versión del 09:50 afirmaba que existía un `RevertThemeSyncEvent` declarado en `app_theme_event.dart:19`; ese evento nunca existió —la línea 19 era `RetryThemeSyncEvent`—. El árbol indexado ahora agrega `RevertThemeEvent` con handler.)
- **2.4 ampliado** con dos mecanismos verificados que la versión original no separaba: `withDraft` limpia el error y conserva el draft (`base_state.dart:51-57`), así que previsualizar después de un fallo borra el aviso; y `canRetryLastSync` se infiere de `hasDraft` (`app_theme_bloc.dart:56`), no de una escritura fallida.
- **2.7 actualizado.** `cupertino_icons` y `json_annotation` ya no están en `pubspec.yaml`: se eliminaron en `4577113`, el commit que agregó esta revisión. Quedaban `flutter_svg`, `stream_transform` y `drift_flutter`, y `path` sin declarar (esto último resuelto en el árbol indexado el 10:20). Se agregó `ErrorEvent.error` a las inconsistencias de estilo.
- **Encabezado actualizado:** `flutter test` re-ejecutado (38 en verde) y versiones reales del entorno (Flutter 3.50.3, `material_ui` 1.13.0; las constantes de densidad siguen en ±4.0, así que 2.5 no cambia).
- **Sección 5:** las decisiones 2 y 3 de la versión original quedaron resueltas; se agregó la decisión de dónde vive el descarte y qué limpia.
- **2.1 cerrado (20-12-2026 09:57).** `docs/architecture.md` y `AGENTS.md` se reescribieron al estado real: feature de tema en `app/theme` con capas `domain`/`data`/`presentation`, excepción Drift acotada a `core/database/`, acceso permitido de `features/` a `app/theme` y a `app/di/injector.dart` solo para singletons de `core/`, taxonomía de errores, diagnósticos, casos de uso y desviaciones conocidas. La decisión 1 de la sección 5 queda tomada: `app/theme` es el modelo definitivo.
- **Corrección menor:** `ErrorTag.framework` está en `error_tag.dart:28` en el árbol indexado (estaba en `:27` antes de agregar `dbStateError`).

**Segunda revisión del árbol indexado (20-12-2026 10:20).** Verificación sobre el índice actual (cambios aún sin commit sobre `HEAD 4577113`): `flutter analyze` → 2 `info` (deprecaciones del generador de l10n), `flutter test` → 38 en verde. Hechos verificados y cambios en el documento:

- **Cerrado:** documentación y reglas realineadas (2.1); `VisualDensityType.system` eliminado y defaults en `standard` (2.5); `path` declarado y `ignore_for_file` eliminado (`pubspec.yaml:34`, `connection.dart:5`) (2.7); `l10n.yaml:5` con `nullable-getter: false` y `context.t` sin `!`; escapes de `diagnostics_record_factory.dart` corregidos; 3 `prefer_initializing_formals` silenciados en `analysis_options.yaml:10`.
- **Parcial:** descarte ahora con `RevertThemeEvent` + `_onRevertTheme` + `withoutDraft()` (`app_theme_event.dart:18`, `app_theme_bloc.dart:50-53,64-73`, `base_state.dart:43-49`), pero sin emisor en UI ni test (2.4); `StateError` mapeado a `dbStateError` (`exception_mapper.dart:48-55`), pero con colisión de código 1014 contra `dbNotADb` (`:173`), alcance global a todo `StateError` y sin test (2.3); `VisualDensityType.spacious` sigue con ejes invertidos (2.5); el lint de escapes quedó resuelto, pero `_fixedStackTrace` sigue devolviendo `archivo:línea` (2.2).
- **Sin cambios:** diagnósticos sin procesadores registrados ni `Diagnostics.error` ni nivel correcto (2.2); `watchSingle()` sin `watchSingleOrNull` + semilla (2.3); guardar calcula el modo siguiente en vez de promover el borrador, `canRetryLastSync` derivado de `hasDraft`, tercer FAB y textos hardcoded (2.4, 2.7); `schemaUpgrade` vacío y sin test de esquema (2.6); 3 dependencias sin uso restantes (2.7).
- **Defecto nuevo detectado en esta revisión:** duplicación del código `1014` entre `ErrorTag.dbStateError` (`exception_mapper.dart:51`) y `ErrorTag.dbNotADb` (`:173`); corregir en 2.3 antes de dar por cerrado el mapeo de `StateError`.
- **Documentación sincronizada:** `docs/architecture.md` §6, §8 y §11 actualizados con `withoutDraft`, `StateError` mapeado, `context.t` no nullable, `VisualDensityType.spacious` y el ciclo del borrador real; se corrigieron las menciones a `RevertThemeSyncEvent` y al conteo de `ErrorTag` (27).

No se modificó código en estas correcciones: es solo documentación.


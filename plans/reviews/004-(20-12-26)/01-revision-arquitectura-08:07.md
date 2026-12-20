# 01 · Revisión de arquitectura — ReForge

- **Fecha:** 20-12-2026 08:07
- **Alcance:** `lib/` y `test/` completos en `HEAD e77bf6a` (árbol de trabajo limpio), contrastados con `docs/architecture.md`, `AGENTS.md`, `pubspec.yaml`, `build.yaml`, `l10n.yaml`, `analysis_options.yaml` y las fuentes en pub-cache de `drift` 2.35.4, `material_ui` 1.11.1, `analyzer_kit_annotation` 2.0.0 y el SDK de Flutter 3.50.1.
- **Punto de comparación:** `HEAD e77bf6a`. Continúa `plans/reviews/003-(12-12-26)/01-verificacion-concurrencia-tema-10:40.md` y `plans/reviews/003-(12-12-26)/02-revision-modelo-data-draft-11:28.md`. Commits desde la última revisión: `cd8929e` (reagrupado de utilidades de `core/`), `1aa20d5` y `235c4c3` (diagnósticos), `8a51cf8` y `29ec240` (modelo de datos del tema), `a65066c` (casos de uso), `fb77916` y `8d32ef8` (igualdad), `e77bf6a` (UUIDs en registros).
- **Verificación ejecutada:** `flutter analyze` → 7 issues, todos `info` (2 en archivo generado, 5 en código: `prefer_initializing_formals` ×3 y `unnecessary_string_escapes` ×2); sin errores ni warnings. `flutter test` no se re-ejecutó en esta sesión porque su ejecución fue rechazada; la última corrida registrada fue de 38 pruebas aprobadas (`003-02`, 12-12 11:30) y el suite cambió después en `a65066c`, así que conviene re-ejecutarlo antes del próximo cambio.
- **Conclusión:** el código avanzó en las direcciones que las revisiones anteriores marcaron (serialización de escrituras, modelo `draft`, casos de uso, taxonomía de errores con tests, snapshots de esquema) y la suite de pruebas ya no está vacía. Lo que más cuesta hoy es estructural: `docs/architecture.md` y las reglas de `AGENTS.md` describen otra app, el equipo instaló un subsistema de diagnósticos que hoy no registra nada, y siguen abiertos los defectos de datos heredados (reintento vs borrador, lectura `watchSingle`, `onUpgrade` vacío). Ninguno de los hallazgos de esta revisión es nuevo sin más: los que vienen de `002-01` y `003-02` se marcan como abiertos para que nada se pierda entre revisiones.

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

- La cascada de escrituras de `003-01` 2.1 sigue cerrada: todos los pipelines usan `sequential()` y no existe `_reverse()` (`app_theme_bloc.dart:30-48`).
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
| `VisualDensityType` fuera de infrastructure | 002-01 2.5 | Parcial: movido, pero `system` y `spacious` siguen defectuosos (2.5) |
| Ciclo dominio ↔ infraestructura | 002-01 2.5 | Abierto: el dominio sigue importando UI (2.5) |
| `canRetryLastSync` = "hay draft" | 003-02 2.1 | Abierto (2.4) |
| Vista previa → guardar persiste otro modo | 003-02 2.2 | Abierto (2.4) |
| `watchSingle` + `StateError` sin mapear | 002-01 2.7 | Abierto (2.3) |
| Taxonomía de errores con un solo consumidor | 002-01 2.7 | Abierto (2.3) |
| Documentación describe otra app | 002-01 2.10, 003-01/003-02 | Abierto y más grande (2.1) |
| `onUpgrade` vacío, sin test de esquema | 002-01 fase 1 | Abierto (2.6) |

---

## 2. Hallazgos explicados

### 2.1 La documentación y las reglas describen otra app, y las reglas ya no describen dónde vive el código

**Qué pasa hoy.** `docs/architecture.md` se declara fuente de verdad (`:3`) y `AGENTS.md` exige corregirlo en el mismo cambio que lo contradiga. Desde `002-01` 2.1 la brecha creció. Lo que el documento dice y lo que hay:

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

**Recomendación: A, con las reglas escritas en el mismo cambio.** El criterio: la decisión de ubicación ya está tomada de facto por el historial de commits y por el layout de tests; lo único que falta es que los documentos la digan. B sigue en pie solo si el equipo decide volver al modelo de tres contenedores — es una decisión de equipo, no técnica, y está en la sección 5. Lo que no es opcional es escribir la regla de acceso: mientras `HomePage` pueda hacer `getIt<Diagnostics>()`, el grafo de dependencias no sirve como mapa.

---

### 2.2 El subsistema de diagnósticos está completo por fuera y no registra nada por dentro

**Qué pasa hoy.** Existe una fachada `Diagnostics` (`core/utils/diagnostics/diagnostics.dart:8-22`), un servicio con bucle serial (`diagnostics_service.dart:8-33`, `diagnostics_loop.dart:6-33`), un factory de registros (`diagnostics_record_factory.dart:6-45`) y dos procesadores: `ConsoleLogsProcessor` (`processors/console_logs_processor.dart:6-15`) y `ReportsProcessor` (`processors/reports_processor.dart:4-13`), este último con sus archivos auxiliares vacíos (`report_buffer.dart`, `report_file_manager.dart`, `report_sender.dart`, `diagnostics_sanitizer.dart`, todos de 1-2 líneas). El mecanismo del fallo silencioso:

- `DiagnosticsService._processors` arranca vacío (`diagnostics_service.dart:12`) y `addProcessor` (`:31-32`) **no se llama desde ningún lugar del proyecto** (verificado por búsqueda en `lib/` y `test/`). El generador de DI solo registra `DiagnosticsService`, `DiagnosticsRecordFactory`, `Diagnostics` y el resto (`injector.config.dart:39-64`): ningún procesador.
- Por lo tanto cada `Diagnostics.log(...)` crea un registro y lo despacha a un `_handle` que recorre una lista vacía (`diagnostics_service.dart:18-26`): el registro se descarta. El único consumidor hoy es `getIt<Diagnostics>().log('HomePage')` en `home_page.dart:20`, que corre en cada `build` — con `StackTrace.current` y `Uuid()` por reconstrucción.
- Además, `Diagnostics.error(AppException)` (`diagnostics.dart:21`) no se llama nunca, y si se llamara el registro saldría con nivel `info`: `DiagnosticsRecord.level` defaulta a `DiagnosticLevel.info` (`diagnostics_record.dart:22`) y `DiagnosticsRecordFactory.exception()` no lo cambia (`diagnostics_record_factory.dart:23-35`).
- El filtro de producción lee la fuente equivocada: `ConsoleLogsProcessor` decide con `Platform.environment['FLAVOR'] == 'prod'` (`console_logs_processor.dart:10`). El flavor de ReForge es un concepto de build (`android/app/build.gradle.kts:30` `flavorDimensions += "dev"`, `pubspec.yaml:49` `default-flavor: dev`), no una variable de entorno del proceso; en móviles `Platform.environment` está prácticamente vacío, así que el corte nunca se activa y el log de consola correría incluso en prod si el procesador estuviera registrado.
- El registro es mutable y sin igualdad (`diagnostics_record.dart:5-13`: campos `String uuid; String message; ...` no `final`, sin `Equatable`), contra la convención declarada del proyecto ("clases `final` inmutables", `docs/architecture.md:18`).
- Menores del mismo subsistema: `_fixedStackTrace` asume al menos dos líneas de stack y su regex termina devolviendo `archivo:línea`, no el nombre de la función (`diagnostics_record_factory.dart:37-44`; el lint `unnecessary_string_escapes` lo señala en `:41-42`); `toJson()` usa `compute` con un closure que captura `this` (`diagnostics_record.dart:26`) — el SDK documenta que la captura debe ser enviable entre isolates (Flutter 3.50.1, `foundation/isolates.dart:71-77`), hoy lo es porque todos los campos son primitivos, pero cualquier valor no enviable en `data` lo rompe en runtime; `Uuid()` se instancia en cada llamada (`diagnostics_record_factory.dart:14,28`); `DiagnosticsLoop.record` no protege contra `add` después de `stop()` (`diagnostics_loop.dart:17,29-32`), aunque `stop()` hoy no se llama.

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

**Qué pasa hoy.** La infraestructura es la mejor resuelta del proyecto —`AppException` sellada con `code`/`tag` (`core/utils/error/exceptions/app_exception.dart:10-31`), `mapException` con mapeo verificado contra drift 2.35.4 (`exception_mapper.dart:11-177`; `DriftWrappedException`, `InvalidDataException` y `CouldNotRollBackException` existen en `drift-2.35.4/lib/src/runtime/exceptions.dart:4,25,53`), 26 `ErrorTag` con mensajes exhaustivos en dos idiomas (`error_tag_l10n.dart:9-38`, test que recorre todos los tags en ambos locales)— pero el circuito tiene cuatro huecos, todos heredados de `002-01` 2.7 y verificados hoy:

- **Lectura frágil.** `watchTheme()` usa `watchSingle()` (`theme_repository_impl.dart:17-21`). Si la consulta no devuelve exactamente una fila, drift lanza `StateError('Expected exactly one element, but got N')` (`drift-2.35.4/lib/src/utils/single_transformer.dart:18,41`). `mapException` no contempla `StateError`: cae en `UnknownException` 9001 (`exception_mapper.dart:143-147`), el usuario ve "Ocurrió un error inesperado" y el diagnóstico apunta a lo equivocado.
- **Un solo consumidor.** `mapException` solo se usa en `AppThemeBloc` (`app_theme_bloc.dart:27,113`) y `messageFor` solo en `HomePage` (`home_page.dart:34`). No hay `runZonedGuarded`, `FlutterError.onError` ni `PlatformDispatcher.instance.onError` en el arranque (`main.dart:6-9`, `bootstrap.dart:4-11`): cualquier error fuera de esa escritura de tema no pasa por la taxonomía.
- **Decoración muerta.** `code` se escribe pero solo se lee en tests; `ErrorTag.framework` tiene mensaje pero ningún mapeo lo produce (`error_tag.dart:28`, sin consumidor en `exception_mapper.dart`).
- **La UI de error vive en una feature.** El `BlocListener` con SnackBar está en `HomePage` (`home_page.dart:21-43`); la próxima pantalla que escriba tendrá que copiarlo o perder el aviso. Y `BaseState.copyWith` no puede limpiar el error (`base_state.dart:51-56` usa `error ?? this.error`); solo `withData`/`withDraft` lo limpian.

**Por qué importa.** La inversión en errores tipados no rinde si el resto de los errores del proyecto no pasa por ella. El caso "falta la fila" es el más probable en una base de una sola fila sembrada por `onCreate` (si alguien borra la fila o el seed falla): se muestra un mensaje genérico que mandará al equipo a buscar un fallo donde no está.

**Opciones.**

- **A) Cerrar el circuito:** lectura tolerante (`watchSingleOrNull()` + semilla del dominio si falta la fila), mapeo explícito de `StateError` a un tag de datos, y un presentador global en `app/` que escuche errores y decida SnackBar/acción.
  - Costo: medio (una pieza nueva en `app/` y ajustes en repositorio y mapper).
  - Contrapartida: el presentador global necesita una convención de "error activo" para no duplicar avisos.
- **B) Solo corregir lectura y mapper** (`watchSingleOrNull` + rama para `StateError`).
  - Costo: bajo.
  - Contrapartida: los errores de futuras pantallas siguen sin canal y cada una inventa su SnackBar.
- **C) Decidir el destino de `code` y `framework`** (registrarlos en los diagnósticos del 2.2 o eliminarlos) como parte de A o B.
  - Costo: bajo.
  - Contrapartida: ninguna; es una decisión de observabilidad que se resuelve junto con el mecanismo de diagnóstico.

**Recomendación: B ahora, el presentador global cuando exista una segunda pantalla que pueda fallar.** El criterio es el de `002-01` 2.7: la lectura tolerante y el mapeo de `StateError` protegen el único camino de escritura que existe; el presentador global se justifica con la segunda feature del roadmap, que el inventario garantiza. `code` y `framework` se resuelven en la sección 5 junto con la pregunta de telemetría.

---

### 2.4 `draft` sirve a la vez de vista previa y de destino del reintento, y guardar persiste un modo distinto al mostrado

**Qué pasa hoy.** Heredados de `003-02` 2.1 y 2.2, siguen abiertos en el código actual:

- `canRetryLastSync => state.themeState.hasDraft` (`app_theme_bloc.dart:51`). El draft se llena también con la vista previa (`_onChangeTheme` con `shouldSync: false`, `:59-71`), no solo con fallos. Solo se limpia cuando la base confirma (`withData` en `_onSyncTheme`, `:117-126`). Si el usuario previsualiza sin guardar nada y luego llega cualquier error, el SnackBar ofrece "Reintentar" (`home_page.dart:35-40`), y pulsarlo persiste (`_onRetryThemeSync`, `:88-95`) un valor que el usuario nunca guardó.
- El FAB de guardar calcula el modo siguiente desde lo que se ve (`home_page.dart:68-80`: `theme = draftOrData`, `mode = siguiente(theme.themeMode)`, `ChangeThemeEvent(theme.copyWith(themeMode: mode), shouldSync: true)`). Si hay un borrador visible, se persiste el modo siguiente al borrador, no el borrador. El defecto exacto que describía `003-02` 2.2 con su prueba determinista (`A SHOWN: light -> NEXT: dark; A WRITES: [dark]`).
- El tercer FAB de demostración sigue ahí (`home_page.dart:84-100`): texto hardcoded `'Some Error'` (`:91`), icono `Icons.save` duplicado del FAB anterior (`:99`) y un `RetryThemeSyncEvent` que dispara sin que haya fallado nada — con la semántica actual, ese botón puede persistir un borrador.

**Por qué importa.** Es el defecto de producto más visible: la interfaz muestra un tema y se guarda otro. Y el camino de reintento puede escribir sobre la única fila de la base un valor que el usuario solo previsualizó, sin posibilidad de recuperación (no hay backup ni historial). Con 15 áreas funcionales en el roadmap, el patrón "la UI calcula el valor y el Bloc lo persiste" se replica en cada pantalla de preferencias.

**Opciones.**

- **A) El guardado promueve el borrador:** un evento del tipo "guardar lo pendiente" sin que la UI calcule el valor; el destino del reintento se escribe solo en el `catch` de `_syncTheme`.
  - Costo: bajo-medio (un evento nuevo, quitar el cálculo de los FAB, un test por camino).
  - Contrapartida: hay que definir qué pasa si no hay borrador (¿guardar el valor actual? ¿no-op?).
- **B) Eliminar la vista previa** y dejar un solo camino de guardado (recomendación original de `003-02` 2.2-B).
  - Costo: bajo.
  - Contrapartida: desaparece "probar sin aplicar", hoy sin requisito escrito que lo pida.
- **C) Mantener el estado actual** y fijar la semántica con tests.
  - Costo: cero.
  - Contrapartida: convierte en comportamiento esperado justo el defecto; la suite dejaría de fallar, no el problema.

**Recomendación: B si no hay requisito escrito de previsualización; A si lo hay.** El criterio es el mismo de `003-02`: si el único efecto del cambio es persistir, no hay motivo para dos fuentes. La decisión es de producto y está en la sección 5. El tercer FAB debe desaparecer en cualquier opción: genera reintentos artificiales y textos no localizados.

---

### 2.5 Dos valores de densidad no representan lo que dicen, y el dominio sigue dependiendo de UI

**Qué pasa hoy.** Heredado de `002-01` 2.5, verificado contra `material_ui` 1.11.1:

- `VisualDensityType.system` se define como `VisualDensity.standard` (`app/theme/domain/entities/theme.dart:56`) y `fromDensity` recorre los valores en orden con `standard` primero (`:62-66`): **nunca devuelve `system`**. Es un valor muerto con un nombre que induce a error; el seed lo confirma: `on_create.dart:15-17` siembra `fromDensity(kThemeVisualDensity)` con `kThemeVisualDensity = VisualDensity.standard` (`core/utils/constants/theme.dart:6`), así que la fila nace con `standard` aunque `ThemeEntity` defaultee a `system` (`theme.dart:16`).
- `spacious` combina `horizontal: VisualDensity.maximumDensity` con `vertical: VisualDensity.minimumDensity` (`theme.dart:50-55`). En `material_ui` 1.11.1 esos valores son `4.0` y `-4.0` (`lib/src/theme_data.dart:3317,3320`): la densidad resultante es más ancha en horizontal y más apretada en vertical. No es "espaciosa" en ningún eje de forma coherente.
- El dominio importa UI: `theme.dart:2-3` trae `flex_color_scheme` y `material_ui` (`ThemeMode`, `VisualDensity`). La desviación registrada en `docs/architecture.md:161` sigue vigente; lo que cambió es que `VisualDensityType` ya vive en dominio (avance hacia la corrección).
- Además, el formato persistido depende de los nombres de enum de terceros (`textEnum<ThemeMode>()`, `textEnum<FlexScheme>()`, `theme_model.dart:11-15`): un renombre en `flex_color_scheme` vuelve ilegibles las filas guardadas.

**Por qué importa.** Mientras el dominio importe UI e infraestructura no se puede usar desde un isolate, un script o un test de mantenimiento sin arrastrar Flutter. Los dos valores de densidad son defectos concretos y persistidos como texto: un usuario que elija "espacioso" obtiene lo contrario en vertical. Y como el formato guardado son nombres de enums ajenos, un breaking change de UI se convierte en una migración de datos.

**Opciones.**

- **A) Enum propio en dominio sin Flutter, más mapper en presentación** (opción A de `002-01` 2.5): `VisualDensityType` sin `VisualDensity`, y enums propios con código estable para `ThemeMode`/`FlexScheme` con valor persistido.
  - Costo: medio-alto (mapper, cambio de formato persistido, seed, tests).
  - Contrapartida: una capa de traducción más y una migración si ya hay instalaciones con datos.
- **B) Corregir solo los dos valores:** `system` → algo que lo represente (o eliminarlo si `ThemeMode.system` ya cubre el "seguir al sistema"), y `spacious` con densidades coherentes en ambos ejes.
  - Costo: bajo.
  - Contrapartida: el dominio sigue dependiendo de Flutter y `flex_color_scheme`; el formato persistido sigue atado a nombres de terceros.
- **C) Documentarlo como desviación y seguir** (estado actual de `docs/architecture.md:161`).
  - Costo: cero.
  - Contrapartida: el patrón se copia en cada modelo nuevo del roadmap.

**Recomendación: B ahora, A cuando exista un segundo consumidor de `ThemeEntity` fuera de la UI o la primera instalación con datos que importen.** El criterio es el de `002-01` 2.5: B elimina los defectos concretos con poco trabajo; A se justifica cuando el formato persistido deba sobrevivir a un cambio de `flex_color_scheme`. Al corregir `system`, decidir si se elimina o se redefine: si se redefine el valor persistido cambia y hace falta migración (con `schemaVersion` y `onUpgrade`, ver 2.6).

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

- **Dependencias declaradas y sin usar** (verificado por búsqueda en `lib/` y `test/`): `flutter_svg` (`pubspec.yaml:22`), `json_annotation` (`:25`), `cupertino_icons` (`:18`), `stream_transform` (`:32`) y —nuevo desde la última revisión— `drift_flutter` (`:28`), que no se importa en ninguna parte: la conexión usa `drift/native.dart` y `sqlite3` directamente (`connection.dart:4-8`).
- **Dependencia no declarada:** `connection.dart:7` importa `package:path/path.dart` sin estar en `pubspec.yaml`, con `depend_on_referenced_packages` silenciado en `:1`.
- **Configuración residual:** `drift_schemas/` vacío en la raíz (residuo de una generación previa; el directorio real es `lib/core/database/schemas/`, `build.yaml:8`); `assets/` vacío pero declarado (`pubspec.yaml:52-53`) con un `assets.gen.dart` que genera una clase vacía; `l10n_unstranslated.json` es `{}` y está versionado (aceptable si se quiere como barrera, documentarlo).
- **Código muerto:** `AppThemeState.withTheme` (`app_theme_state.dart:16-18`) sin llamadores; `BaseState.hasData` (`base_state.dart:21`) siempre `true` porque `data` es no nullable; `RouterObserver` (`app/routing/observer/router_observer.dart:1`) es una clase vacía sin referencia; `Diagnostics.error()` sin consumidor (ver 2.2); claves ARB `hello` y `dismiss` sin uso en ambos idiomas.
- **Textos hardcodeados fuera de ARB:** `'Home'` (`home_page.dart:46`) y `'Some Error'` (`:91`), contra la regla de `AGENTS.md` ("textos nuevos en `app_en.arb` y `app_es.arb`").
- **Inconsistencias de estilo ya señaladas:** cinco constructores llamados `new` (`app.dart:26`, `home_page.dart:12`, `app_theme_bloc.dart:20`, `theme_model.dart:30`, `diagnostics_record.dart:15`); `.idea/` sigue versionado (16 archivos en `git ls-files`) aunque `.gitignore` lo ignora; `l10n.yaml` no define `nullable-getter: false`, por lo que `context.t` necesita el `!` de `build_context.dart:5`; los dos `deprecated_member_use` de `app_localizations.dart:90-91` (`GlobalMaterialLocalizations`/`GlobalCupertinoLocalizations` del generador) siguen siendo ruido conocido en archivo generado.

**Por qué importa.** Cada elemento suelto es menor; juntos normalizan la idea de que "luego se limpia". Las dependencias muertas son las más caras: `drift_flutter` y `stream_transform` sugieren intenciones que el código no toma, y confundirán a quien lea el `pubspec` buscando cómo se accede a la base.

**Opciones.**

- **A) Un cambio de higiene único:** quitar las cinco dependencias sin uso y declarar `path` (o dejar de importarlo), borrar `drift_schemas/` raíz, eliminar el código muerto listado, mover los dos textos a ARB y decidir si `.idea/` sale del índice (`git rm -r --cached .idea/`).
  - Costo: bajo, sin riesgo de comportamiento.
  - Contrapartida: ninguna relevante; conviene que sea un commit aparte para no mezclarlo con cambios de comportamiento.
- **B) Ir limpiando pieza por pieza en cada cambio.**
  - Costo: cero ahora.
  - Contrapartida: el ruido persiste y las dependencias muertas se propagan a las siguientes features.

**Recomendación: A como commit independiente.** El criterio: no toca comportamiento, así que su riesgo es casi nulo y su valor es que el próximo `build_runner` y el próximo `pub get` empiecen desde un árbol limpio.

---

## 3. Riesgos transversales

- **Tests y CI.** No existe `.github/`: `flutter analyze` y `flutter test` se ejecutan a mano. La suite actual cubre bien el mapper de errores (19+ casos, incluyendo códigos SQLite extendidos), la exhaustividad de los tags en ambos locales y cuatro caminos del BLoC del tema, pero no cubre: el repositorio contra una base real, el seed de `onCreate`, el camino preview→guardar de `003-02` 2.2, ni nada de diagnósticos. Además, esta revisión no pudo re-ejecutar la suite (verificación rechazada por el usuario) y el suite cambió después de la última corrida registrada: la primera acción práctica pendiente es un `flutter test` en verde en `HEAD`.
- **Datos.** Una sola fila de tema, sin backup ni historial (`theme_repository_impl.dart:24-39`, `insertOnConflictUpdate` sobre `kThemeId`). Los defectos 2.4 (reintento de borrador, guardar otro modo) y 2.6 (migración sin probar) escriben o leen sobre esa fila sin red. El snapshot v1 es la línea base y está en el directorio correcto.
- **Configuración y builds.** El flavor se define en build (`android/app/build.gradle.kts:30`, `pubspec.yaml:49`) pero el código que debería respetarlo lee `Platform.environment` (2.2). Los archivos generados ahora se versionan de forma unificada (bien), pero `app_localizations*.dart` referencia APIs deprecadas del generador de l10n: o se actualiza la herramienta que lo genera o queda como ruido documentado.
- **Reglas del proyecto.** Del checklist de `AGENTS.md`: falla "Cambios de `schemaVersion` incluyen `onUpgrade`" en espíritu (el hook existe pero vacío, 2.6); falla "Tests nuevos ejercitan la feature por su interfaz pública" en cobertura (el BLoC sí, el repositorio y el seed no); falla la dirección de dependencias tal como está escrita (2.1); y la regla "Si el código contradice `docs/architecture.md`, actualizar el documento en el mismo cambio" lleva tres revisiones incumplida (2.1).
- **Documentación.** `docs/architecture.md` no solo describe otra estructura: además no menciona dos subsistemas enteros (diagnósticos y errores tipados) que ya son centrales. Mientras eso dure, cada feature nueva del roadmap nace con dos mapas contradictorios.

---

## 4. Hoja de ruta

Ordenada por costo de equivocarse, no por gravedad percibida.

| Fase | Objetivo | Decisión que requiere | Costo | Riesgo si no se hace |
|---|---|---|---|---|
| **1 · Codificar la estructura** | Actualizar `docs/architecture.md` y las reglas de `AGENTS.md` al estado real (theme en `app/`, excepción Drift, acceso a DI, subsistemas nuevos) | ¿`app/theme` es el modelo definitivo o se vuelve a `features/`? | Bajo | Cada feature nueva del roadmap elige mal su ubicación; `AGENTS.md` sigue exigiendo algo que el código no cumple |
| **2 · Proteger los datos** | Test de esquema con base en memoria; plantilla de `onUpgrade` + `beforeOpen` antes del primer bump; re-ejecutar la suite en verde | Ninguna | Bajo-medio | La primera migración abre contra un esquema viejo y falla en campo, sobre la única fila que existe |
| **3 · Un solo camino de escritura del tema** | Guardar promueve el borrador (o se elimina la preview); destino del reintento solo en `catch`; quitar el tercer FAB | ¿Existe requisito escrito de previsualizar? | Bajo | Se persiste un tema distinto al mostrado; "Reintentar" guarda una vista previa |
| **4 · Cerrar el circuito de errores** | `watchSingleOrNull` + semilla de respaldo; mapear `StateError`; decidir `code`/`framework`; presentador global cuando haya segunda pantalla | ¿UX de error global o por pantalla? ¿`code` para logs/telemetría? | Bajo-medio | Fallos silenciosos y diagnósticos equivocados que se replican en cada feature |
| **5 · Encender los diagnósticos** | Registrar procesadores; `level: error` en excepciones; flavor desde fuente real de build; sacar `log('HomePage')` de `build` | ¿Qué hace `ReportsProcessor` y a dónde van los reportes? | Bajo-medio | El subsistema finge registrar y no registra; el log de consola correría en prod |
| **6 · Higiene** | Commit independiente: dependencias muertas fuera, `path` declarado, código muerto y textos hardcoded eliminados, `drift_schemas/` raíz fuera | Ninguna | Bajo | Ruido permanente que se normaliza y se propaga |

**Secuencia sugerida:** 1 → 2 → 3 → 4 → 5 → 6. La 1 va primero porque decide dónde quedan los archivos que las demás tocan y porque es obligación vigente de `AGENTS.md`; la 2 es la única que protege lo irrecuperable; la 3 necesita una decisión de producto antes de codificarse; la 4 y la 5 son independientes entre sí y pueden ir en cualquier orden relativo; la 6 se intercala cuando libre un hueco.

---

## 5. Decisiones abiertas

Requieren criterio de producto o de equipo; no se resuelven en esta revisión.

1. **¿`app/theme` es el modelo definitivo?** La decisión se tomó de facto (commits `29ec240`, `a65066c` y el layout de tests), pero `AGENTS.md` y `docs/architecture.md` dicen lo contrario. Define si se escriben las reglas nuevas (opción A de 2.1) o se mueve la feature (opción B).
2. **¿Existe un requisito escrito de "previsualizar sin aplicar"?** Define si el tema tiene un solo camino de guardado (2.4-B) o borrador explícito con guardado que lo promueva (2.4-A). Heredada de `003-02` pregunta 1.
3. **¿"Reintentar" debe persistir un borrador de la UI o solo el valor que falló al escribir?** Define si `draft` y destino del reintento pueden seguir compartiendo campo. Heredada de `003-02` pregunta 2.
4. **¿Se conserva el tercer FAB de demostración?** Genera reintentos artificiales y textos no localizados; con la semántica actual ya no es inofensivo. Heredada de `003-02` pregunta 3.
5. **¿La UX de error es global o por pantalla? ¿Se conserva `code` (y `ErrorTag.framework`) para logs y telemetría, o se eliminan?** Define el alcance de 2.3 y la conexión con los diagnósticos. Heredada de `002-01` pregunta 4.
6. **¿`material_ui` es la regla permanente de widgets y `ThemeData`?** Si lo es, debe quedar escrito junto con la implicación de no importar `package:flutter/material.dart`; el generador de l10n todavía referencia las versiones deprecadas de Flutter (2.7). Heredada de `002-01` pregunta 5.
7. **¿Qué debe hacer `ReportsProcessor`: qué contiene un reporte, cuándo se voltea el buffer y a quién se le envía?** Sin esto, 2.2-A (encender diagnósticos) solo puede registrar la mitad de consola. Nuevo: los archivos `report_buffer`, `report_file_manager` y `report_sender` existen como placeholder y su propósito no está escrito en ninguna parte.
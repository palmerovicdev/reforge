# Arquitectura de ReForge

> **Fuente de verdad** para estructura y dependencias. Si el código y este documento difieren, se corrige el documento en el mismo cambio.

ReForge es una app Flutter **offline-first** de entrenamiento. La organización es **feature-first con capas internas**: cada funcionalidad es dueña de su modelo, lógica y presentación. `app/` compone la aplicación y aloja la feature de aplicación del tema; `core/` concentra la infraestructura compartida y las primitivas reutilizables.

## Resumen rápido

| Tema | Decisión en ReForge |
|---|---|
| Organización | Feature-first con capas internas: `domain/{entities,repositories,use_cases}`, `data/{models,repositories}`, `presentation/{bloc,pages,widgets}` |
| `app/` | Composition root (arranque, DI, router, generados) **más** la feature de aplicación `theme/` con las mismas capas internas |
| `core/` | Infraestructura compartida (base de datos, migraciones, diagnósticos, l10n, extensiones, constantes, estados base, taxonomía de errores) |
| Estado | `flutter_bloc` (`Bloc`/`Cubit`) + `BaseState<T>` (`data`/`draft`/`error`) y `Equatable` |
| Errores | `AppException` sellada (`code`, `tag`) + `ErrorTag`; `mapException` en la frontera de datos; `ErrorTagL10n.messageFor` en la UI |
| DI | `get_it` + `injectable`; auto-registro de BLoCs/Cubits `Bloc$|Cubit$`; el resto con `@singleton`/`@Singleton(as: ...)` |
| Navegación | `go_router` con una clase por ruta que implementa `AppRoute` |
| Persistencia | Drift + SQLite en `core/database`; tablas y `@UseRowClass` en la capa `data` de la feature; repositorios reactivos |
| Diagnósticos | Fachada `Diagnostics` → `DiagnosticsService` con bucle serial → procesadores (hoy sin registrar; ver §11) |
| Localización | ARB en `lib/core/l10n` (`en` y `es`), `context.t` y `messageFor(ErrorTag)` |
| Tests | `flutter_test` en `test/core/` y `test/features/<feature>/` |
| Modelos | Clases `final` inmutables, `Equatable`, `copyWith` manual o generado con `@copyWith`; sin Freezed |

## 1. Los contenedores

La división no es por tipo de archivo, es **por dueño y por uso**.

| Contenedor | Qué contiene | Quién lo usa |
|---|---|---|
| `lib/features/<feature>/` | Negocio de **una** funcionalidad de producto: dominio, datos y presentación | Solo esa feature (y `app/routing` para montar su página) |
| `lib/app/<feature>/` | Feature de **aplicación**, consumida por la raíz o por todas las pantallas. Hoy: `theme/` | `app/app.dart` y las pantallas (`features/home`) |
| `lib/app/` (resto) | Composición: `main` → `bootstrap` → `App`, DI, router, generados | Nadie la importa completa; cada pieza tiene su regla en §2 |
| `lib/core/` | Código **compartido** o sin dueño de feature: base de datos, migraciones, diagnósticos, l10n, extensiones, constantes, estados base, errores | El resto del proyecto |

Frase guía: **`app/` arma, `core/` presta, `features/` decide.**

Para decidir dónde va algo, en este orden:

1. ¿Es configuración transversal que la raíz compone y todas las pantallas observan (como el tema)? → `lib/app/<feature>/` con las mismas capas que una feature.
2. ¿Pertenece a una funcionalidad de producto? → `lib/features/<feature>/`.
3. ¿Lo usan varias features/zonas y no es negocio? → `lib/core/`.
4. ¿Es arranque, DI o navegación? → `lib/app/`.

**La base de datos va en `core/database/`.** Es compartida por todos los repositorios: no va dentro de una feature. Las **tablas y modelos Drift** sí viven en la capa `data` de la feature dueña (hoy `app/theme/data/models/theme_model.dart`).

## 2. Dirección de dependencias

| Dependencia | Estado | Nota |
|---|---|---|
| `app → core`, `app → features` | Permitida | El composition root arma con piezas concretas (`app/routing` monta `HomePage`) |
| `app/<feature> → core` | Permitida | `app/theme/data` usa `core/database`; `app/theme/presentation` usa `core/utils/error` y `core/utils/generics` |
| Dentro de una feature o de `app/<feature>`: `presentation → domain`, `data → domain` | Permitida | `domain` no conoce `data` ni `presentation` |
| `features → core` | Permitida | Uso principal de `core/` |
| `features → app/theme` (dominio y presentación) | Permitida | El tema es un servicio de aplicación que las pantallas observan; hoy `HomePage` importa `app/theme/presentation/bloc` |
| `features → app/di/injector.dart` | Permitida con alcance limitado | Solo para resolver singletons globales de `core/` (hoy `getIt<Diagnostics>()`); los repositorios y BLoCs de la feature llegan por constructor o `BlocProvider` |
| `features → app/app.dart`, `app/bootstrap.dart`, `app/routing/` | **Prohibida** | Las rutas se registran en `app/routing`; la feature expone su página |
| `core → app` o `core → features` | **Prohibida**, salvo la excepción Drift de abajo | |
| `core → features/*/presentation` | **Prohibida** | `core/` no conoce la UI |
| `core/database → tablas, modelos y entidades` de una feature o de `app/<feature>` | Permitida por diseño de Drift | `@DriftDatabase` debe enumerar todas las tablas en tiempo de compilación; `on_create`/`on_upgrade` usan entidades y constantes para sembrar/migrar |
| `core/` (fuera de `database/`) → `app/` o `features/` | **Prohibida** | |

**La excepción de Drift es intencional y concreta:** `core/database/app_database.dart` importa `app/theme/data/models/theme_model.dart` y `app/theme/domain/entities/theme.dart`, y `core/database/migrations/on_create.dart` importa la entidad del tema. Cuando una feature de `lib/features/` defina tablas, `core/database/` podrá importar de ella su tabla/modelo/entidad por el mismo motivo. Fuera de `core/database/`, `core/` no importa nada de `app/` ni de `features/`.

**Regla interna de cada feature:** `presentation` depende de `domain` (y de `core/`), nunca de `data`; `data` implementa los contratos de `domain`; `domain` no conoce `data` ni `presentation`. La dependencia actual de `app/theme/domain/entities/theme.dart` con paquetes de UI está registrada en §11.

## 3. Estructura real de `lib/`

```
lib/
├── main.dart                                  # main() → bootstrap() → App
├── app/
│   ├── app.dart                               # MultiBlocProvider + BlocBuilder → MaterialApp.router
│   ├── bootstrap.dart                         # WidgetsFlutterBinding + configureDependencyInjection()
│   ├── di/
│   │   ├── injector.dart                      # getIt (GetIt.instance) + @InjectableInit
│   │   └── injector.config.dart               # Generado: no editar
│   ├── gen/
│   │   └── assets.gen.dart                    # Generado por flutter_gen: no editar
│   ├── routing/
│   │   ├── app_router.dart                    # GoRouter, AppRoute, rootNavigatorKey
│   │   └── routes/{home,onboarding}.dart      # Implementaciones de AppRoute
│   └── theme/                                 # Feature de aplicación del tema
│       ├── domain/
│       │   ├── entities/theme.dart            # ThemeEntity + VisualDensityType
│       │   ├── repositories/theme_repository.dart
│       │   └── use_cases/{watch,update}_theme_use_case.dart
│       ├── data/
│       │   ├── models/theme_model.dart        # ThemeTable (Drift) + ThemeModel (fila)
│       │   └── repositories/theme_repository_impl.dart
│       └── presentation/
│           ├── app_theme.dart                 # light() y dark() sobre FlexThemeData
│           └── bloc/{app_theme_bloc,app_theme_event,app_theme_state}.dart
├── core/
│   ├── database/
│   │   ├── app_database.dart                  # AppDatabase @singleton, @DriftDatabase(tables: [ThemeTable])
│   │   ├── app_database.g.dart                # Generado: no editar
│   │   ├── connection.dart                    # LazyDatabase sobre db.sqlite (application support)
│   │   ├── migrations/{on_create,on_upgrade}.dart
│   │   └── schemas/app_database/drift_schema_v1.json
│   ├── l10n/
│   │   ├── app_en.arb                         # Plantilla
│   │   ├── app_es.arb
│   │   ├── app_localizations.dart             # Generados: no editar
│   │   ├── app_localizations_en.dart
│   │   ├── app_localizations_es.dart
│   │   └── error_tag_l10n.dart                # messageFor(ErrorTag) exhaustivo
│   └── utils/
│       ├── constants/theme.dart               # Defaults kTheme* (id, modo, esquema, densidad)
│       ├── diagnostics/
│       │   ├── diagnostics.dart               # Fachada @singleton: log() y error()
│       │   ├── application/
│       │   │   ├── diagnostics_service.dart   # Registro de procesadores + bucle serial
│       │   │   ├── diagnostics_loop.dart      # StreamController que drena en orden
│       │   │   ├── diagnostics_processor.dart # Contrato DiagnosticProcessor
│       │   │   └── processors/
│       │   │       ├── console_logs_processor.dart
│       │   │       ├── reports_processor.dart # Placeholder
│       │   │       └── reports_processor/     # Placeholders vacíos (buffer, file manager, sender)
│       │   └── domain/model/
│       │       ├── diagnostics_record.dart
│       │       └── diagnostics_record_factory.dart
│       ├── error/
│       │   ├── error_tag.dart                 # ErrorTag (27 valores, rangos por familia)
│       │   └── exceptions/
│       │       ├── app_exception.dart         # AppException sellada
│       │       ├── database_exception.dart
│       │       ├── io_exception.dart
│       │       ├── parse_exception.dart
│       │       ├── platform_exception.dart
│       │       ├── unknown_exception.dart
│       │       └── exception_mapper.dart      # mapException()
│       ├── extensions/build_context.dart      # extension L10n → context.t
│       └── generics/base_state.dart           # BaseState<T>: data / draft / error
└── features/
    └── home/presentation/home_page.dart
```

## 4. Arranque e inyección de dependencias

`main()` llama a `bootstrap()` y lanza `App`. `bootstrap()` inicializa `WidgetsFlutterBinding` y llama a `configureDependencyInjection()`; **no crea la base de datos**, eso lo hace el DI.

`App` expone `AppThemeBloc` con `MultiBlocProvider` y envuelve `MaterialApp.router` en un `BlocBuilder<AppThemeBloc, AppThemeState>` para reconstruir el tema cuando cambia el estado: `theme: light(theme)`, `darkTheme: dark(theme)` y `themeMode: theme.themeMode`, con `theme = state.themeState.draftOrData` (§6).

`injector.dart` define `getIt` y `@InjectableInit()`. En `build.yaml`, `auto_register: true` con patrones `Bloc$|Cubit$` y `_bloc$|_cubit$` registra automáticamente todo BLoC/Cubit que siga la convención. Los registros actuales son:

- `AppDatabase` como `@singleton`.
- `ThemeRepositoryImpl` como `@Singleton(as: ThemeRepository)`.
- `WatchThemeUseCase` y `UpdateThemeUseCase` como `@singleton`.
- `AppThemeBloc` como `@singleton`, recibiendo los dos casos de uso por constructor.
- `DiagnosticsService`, `DiagnosticsRecordFactory` y `Diagnostics` como `@singleton`.

`injector.config.dart` es generado: no se edita a mano.

## 5. Navegación

`app/routing/app_router.dart` define `router` (`GoRouter`) con `rootNavigatorKey` compartida y `initialLocation: homeRoute.path`. Cada ruta es una clase que implementa `AppRoute` (`path`, `name`, `page`, y `route()` que devuelve un `GoRoute` con hijos opcionales).

Para agregar una ruta: crear `app/routing/routes/<nombre>.dart`, extender `AppRoute`, exportar una instancia `final` y agregarla a la lista `routes` de `app_router.dart`.

## 6. Estado, modelos y errores

- `ThemeEntity` (`app/theme/domain/entities/theme.dart`) es inmutable, `Equatable` y con `copyWith` manual. Campos: `themeMode`, `scheme`, `flexSchemeVisualDensity`, `trueBlack`, `denseTextFields`.
- `ThemeModel` (`app/theme/data/models/theme_model.dart`) extiende `ThemeEntity` y es la fila Drift: `@UseRowClass(ThemeModel)` construye la fila directamente, sin mapper. La tabla `ThemeTable` se declara en el mismo archivo.
- `AppThemeState` (`presentation/bloc/app_theme_state.dart`) envuelve un `BaseState<ThemeEntity>`.
- `BaseState<T>` (`core/utils/generics/base_state.dart`) tiene `data` (último valor confirmado), `draft` (valor pendiente) y `error` (`AppException?`); `draftOrData` es lo que la UI muestra. Sus transiciones son `withData`, `withDraft`, `withoutDraft`, `withError` y `copyWith`; `withData`/`withDraft`/`withoutDraft` limpian el error, `withoutDraft` además descarta el borrador y `withError` conserva el borrador.
- `AppThemeBloc` consume `WatchThemeUseCase` (stream) y `UpdateThemeUseCase` (escritura), encadena los handlers con `sequential()` (`bloc_concurrency`) y mapea fallos con `mapException(error, stack)` antes de emitir `ErrorEvent`.
- La UI resuelve el mensaje con `context.t.messageFor(error.tag)` (`ErrorTagL10n` en `core/l10n/error_tag_l10n.dart`), cuyo `switch` es exhaustivo: agregar un `ErrorTag` sin caso o sin clave ARB no compila.

**Taxonomía de errores:** `AppException` es una clase `sealed` con `code`, `tag`, `message`, `cause` y `stackTrace`; los subtipos son `DatabaseException`, `PlatformException`, `IOException`, `ParseException` y `UnknownException`. `mapException(Object error, [StackTrace? stack])` (`core/utils/error/exceptions/exception_mapper.dart`) traduce errores de drift, SQLite (códigos extendidos y result codes), `StateError`, canales de plataforma, IO/red y parseo; lo no reconocido cae en `UnknownException` (9001). `ErrorTag` agrupa los rangos por familia (base de datos, plataforma, IO/red, parseo, fallback).

**Casos de uso:** cada intención de dominio que expone la UI pasa por un caso de uso en `domain/use_cases/` (`WatchThemeUseCase`, `UpdateThemeUseCase`), que delega en el repositorio. `presentation` no llama al repositorio directamente.

No se crean mappers para operaciones CRUD triviales: `@UseRowClass` cubre la frontera dominio ↔ Drift. El límite que podría justificar uno es dominio ↔ tipos de UI, porque `ThemeEntity` ya usa `ThemeMode` y `FlexScheme`; esa dependencia está registrada en §11.

## 7. Persistencia

| Pieza | Ubicación | Responsabilidad |
|---|---|---|
| `AppDatabase` | `core/database/app_database.dart` | `@singleton`, `@DriftDatabase(tables: [ThemeTable])`, `schemaVersion => 1`, `MigrationStrategy(onCreate: schemaCreate, onUpgrade: schemaUpgrade)` |
| `openConnection()` | `core/database/connection.dart` | `LazyDatabase` sobre `db.sqlite` en el directorio de soporte de la app; `NativeDatabase.createInBackground` |
| `schemaCreate` | `core/database/migrations/on_create.dart` | Crea las tablas (`createAll()`) y siembra la única fila con `kThemeId` y las constantes `kTheme*` |
| `schemaUpgrade` | `core/database/migrations/on_upgrade.dart` | Hook de migración (hoy vacío; ver §11) |
| `ThemeTable` / `ThemeModel` | `app/theme/data/models/theme_model.dart` | Tabla Drift con `@UseRowClass(ThemeModel)`; PK `id`; valores de enum persistidos como texto con `textEnum` |
| `ThemeRepository` | `app/theme/domain/repositories/theme_repository.dart` | Contrato: `watchTheme()` (`Stream<ThemeEntity>`) y `setTheme(ThemeEntity)` |
| `ThemeRepositoryImpl` | `app/theme/data/repositories/theme_repository_impl.dart` | `watchSingle()` sobre `themeTable` limitado a 1 fila e `insertOnConflictUpdate` sobre `kThemeId` |

Los snapshots de esquema se escriben en `core/database/schemas/app_database/` (v1: `drift_schema_v1.json`); `build.yaml` apunta `drift_dev` a `lib/core/database/app_database.dart` con `schema_dir: lib/core/database/schemas`. Se regeneran con `dart run build_runner build`.

**Estrategia de migración:** todo cambio de `schemaVersion` debe rellenar `schemaUpgrade` en `core/database/migrations/on_upgrade.dart`. Antes del primer cambio de esquema conviene añadir un test de esquema con `NativeDatabase.memory()` y el `beforeOpen` con `PRAGMA foreign_keys = ON` cuando aparezcan relaciones.

## 8. Localización

`l10n.yaml` define `lib/core/l10n` como directorio de ARB, `app_en.arb` como plantilla, `app_localizations.dart` como salida y `nullable-getter: false`. Idiomas actuales: `en` y `es`. Todo texto nuevo se agrega en **ambos** ARB. `core/utils/extensions/build_context.dart` expone `context.t` (`AppLocalizations.of(this)`, no nullable), de modo que la UI no depende de la clase generada; `l10n_unstranslated.json` registra las cadenas pendientes (hoy `{}`).

Los mensajes de error se resuelven por tag con `messageFor(ErrorTag)` en `core/l10n/error_tag_l10n.dart`: cada `ErrorTag` tiene su clave `error*` en ambos ARB y su caso en el `switch` exhaustivo. Los archivos `app_localizations*.dart` son generados y se versionan; no se editan a mano.

## 9. Diagnósticos

Subsistema de observabilidad en `core/utils/diagnostics/`:

- `Diagnostics` (fachada `@singleton`): `log(String)` y `error(AppException)` construyen un `DiagnosticsRecord` con `DiagnosticsRecordFactory` y lo encolan en `DiagnosticsService`.
- `DiagnosticsRecordFactory` (`@singleton`): `Uuid().v4()`, mensaje, `scope`/`path` (hoy vacíos), `trace` resumido con `_fixedStackTrace`, `timestamp` y `level` (por defecto `info`).
- `DiagnosticsRecord`: campos `uuid`, `message`, `scope`, `path`, `trace`, `timestamp`, `level` (`info`/`warning`/`error`) y `data`; `toMap()`/`toJson()` (este último con `compute`).
- `DiagnosticsService` (`@singleton`): `DiagnosticsLoop` drena la cola en orden (un registro a la vez); por cada registro recorre los `DiagnosticProcessor` registrados y atrapa fallos de cada procesador.
- `DiagnosticProcessor`: contrato `process(DiagnosticsRecord)`. Implementaciones: `ConsoleLogsProcessor` (filtra por entorno; el log a consola está pendiente) y `ReportsProcessor` (placeholder para sanitizar, bufferizar y volcar reportes).

Estado actual del cableado: ver §11.

## 10. Cómo agregar una feature

1. Crear `lib/features/<feature>/` (o `lib/app/<feature>/` si es de aplicación, como el tema) con las capas que correspondan: `domain/{entities,repositories,use_cases}`, `data/{models,repositories}`, `presentation/{bloc,pages,widgets}`.
2. Definir la entidad inmutable en `domain/entities`, sin importar paquetes de UI ni `data`/`presentation` (desviación conocida del tema en §11).
3. Declarar el contrato del repositorio en `domain/repositories` y su implementación en `data/repositories`.
4. Crear los casos de uso en `domain/use_cases` (`@singleton`, `call`), uno por intención expuesta a la UI.
5. Si la feature define tablas Drift: declarar `Table` y modelo con `@UseRowClass` en `data/models`, registrar la tabla en `@DriftDatabase` de `core/database/app_database.dart` y sembrarla en `on_create.dart`.
6. Si cambia el esquema: subir `schemaVersion` y rellenar `schemaUpgrade`.
7. Nombrar el BLoC/Cubit con sufijo `Bloc`/`Cubit` y el archivo `_bloc.dart`/`_cubit.dart` para el auto-registro; anotar con `@singleton` lo que deba vivir en `getIt`.
8. Mapear los fallos con `mapException` en la frontera de datos/presentación. Si aparece un `ErrorTag` nuevo: agregar clave `error*` en `app_en.arb` y `app_es.arb` y su caso en `error_tag_l10n.dart`.
9. Registrar la ruta en `app/routing/routes/<nombre>.dart` y en la lista de `app_router.dart`.
10. Agregar los textos a `app_en.arb` y `app_es.arb`.
11. Acompañar la feature con tests en `test/features/<feature>/` por su interfaz pública (la feature de tema, con código en `lib/app/theme/`, se prueba en `test/features/theme/`).

## 11. Desviaciones conocidas

| Elemento | Situación |
|---|---|
| `app/theme/domain/entities/theme.dart` importa `material_ui` y `flex_color_scheme` | El dominio usa `ThemeMode`, `VisualDensity` y `FlexScheme`, y `ThemeTable` persiste sus nombres con `textEnum` (`app/theme/data/models/theme_model.dart:11-15`): un renombre en esos paquetes afecta filas guardadas. Corrección pendiente: tipos propios en dominio + mapper en presentación (revisión `002-01` 2.5) |
| `VisualDensityType.spacious` | Combina `horizontal: maximumDensity` con `vertical: minimumDensity` (`app/theme/domain/entities/theme.dart:50-55`): la densidad resultante no es coherente en ambos ejes. Se persiste como texto con `textEnum`; `system` se eliminó del enum y del valor por defecto, que ahora es `standard` (`:16`) |
| `schemaUpgrade` vacío y sin `beforeOpen` | El hook existe en `core/database/migrations/on_upgrade.dart`, pero su cuerpo es vacío; no hay `beforeOpen` con `PRAGMA foreign_keys = ON` ni test de esquema/migración |
| Diagnósticos sin cablear | `DiagnosticsService.addProcessor` no se llama en ningún lugar y los procesadores no están en DI: cada registro se descarta. `ConsoleLogsProcessor` decide con `Platform.environment['FLAVOR']` en vez de una fuente real del flavor de build; `Diagnostics.error` no tiene consumidor; `DiagnosticsRecord` es mutable y sin igualdad; `DiagnosticsRecordFactory.exception` deja `level` en `info` |
| `ErrorTag.framework` y `AppException.code` | `framework` tiene mensaje localizado pero ningún mapeo de `mapException` lo produce; `code` se escribe y hoy solo lo leen los tests |
| `watchSingle` en `ThemeRepositoryImpl.watchTheme()` | Si la fila única falta, drift lanza `StateError`; ahora `mapException` lo traduce a `DatabaseException(dbStateError, 1014)`, pero el código 1014 también lo emite `dbNotADb` (`exception_mapper.dart:173`) y la lectura sigue sin semilla de respaldo |
| Ciclo del borrador del tema | La vista previa llena `draft` y `withDraft` limpia el error; `RevertThemeEvent` tiene handler que llama a `withoutDraft()` (`app_theme_bloc.dart:50-53,64-73`), pero no tiene llamador en la UI ni test; la UI decide el guardado y `canRetryLastSync` se infiere de `hasDraft`. Ver revisión `003-02` y `004` 2.4 |

## 12. Qué evitamos deliberadamente

| Componente | Postura |
|---|---|
| Base de datos en `app/` o dentro de una feature | No: es compartida, va en `core/database/` |
| `core → app` o `core → features` | No, salvo la excepción de Drift en `core/database/` |
| `features → app` (arranque, router, `App`) | No |
| Mappers para CRUD trivial | No; `@UseRowClass` construye el modelo desde la fila |
| Casos de uso por operación de dominio | Sí: uno por intención expuesta (`WatchThemeUseCase`, `UpdateThemeUseCase`) delegando en el repositorio |
| `BaseRepository<T>` genérico | No |
| Inyección manual de cada BLoC/Cubit | No; auto-registro por convención de nombre y `@singleton` |
| Copias del estado en la UI | No; la UI observa el BLoC |
| Freezed | No; se usa `Equatable` con `copyWith` manual o `@copyWith` |
| Editar archivos generados a mano | No (`app_database.g.dart`, `injector.config.dart`, `app_localizations*.dart`, `assets.gen.dart`) |

## Checklist de revisión

- [ ] La dirección de dependencias de §2 se respeta: `features/` no importa `app/app.dart`, `app/bootstrap.dart` ni `app/routing/`; `features/` usa `app/theme` (dominio/presentación) y `app/di/injector.dart` solo para singletons de `core/`.
- [ ] `core/` fuera de `database/` no importa `app/` ni `features/`; `core/database/` solo importa tablas/modelos/entidades por Drift.
- [ ] Los modelos de dominio son inmutables y no importan UI ni `data`/`presentation` (salvo la desviación registrada en §11).
- [ ] La base de datos compartida está en `core/database/` y las tablas nuevas están en `@DriftDatabase`.
- [ ] Un cambio de `schemaVersion` rellena `schemaUpgrade` y actualiza el snapshot.
- [ ] Los errores nuevos tienen `ErrorTag`, mensajes en ambos ARB y caso en `error_tag_l10n.dart`; se mapean con `mapException` en la frontera.
- [ ] El BLoC/Cubit sigue la convención `Bloc`/`Cubit` y `_bloc.dart`/`_cubit.dart`; la lógica vive en el BLoC y el dominio.
- [ ] La ruta está registrada en `app_router.dart` y los textos en ambos ARB.
- [ ] Los archivos generados no se editan a mano.
- [ ] Hay tests que ejercitan la feature desde su interfaz pública (`test/features/<feature>/` o `test/core/`).

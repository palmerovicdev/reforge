# Arquitectura de ReForge

> **Fuente de verdad** para estructura y dependencias. Si el código y este documento difieren, se corrige el documento en el mismo cambio.

ReForge es una app Flutter **offline-first** de entrenamiento. La organización es **feature-first con capas internas**: cada funcionalidad es dueña de su modelo, lógica y presentación. `app/` compone la aplicación y `core/` concentra la infraestructura compartida y las primitivas reutilizables.

## Resumen rápido

| Tema | Decisión en ReForge |
|---|---|
| Organización | Feature-first: `features/<feature>/{domain,infrastructure,presentation}`; `application` solo si orquesta varias operaciones |
| `app/` | Composition root: arranque, DI, router. Sin lógica de negocio |
| `core/` | Infraestructura compartida (base de datos) y primitivas (l10n, extensiones, constantes, estados genéricos) |
| Estado | `flutter_bloc`: `Cubit`, `BaseDefaultState`, `Equatable` y `@CopyWith()` |
| DI | `get_it` + `injectable`, con auto-registro de BLoCs/Cubits por convención de nombre |
| Navegación | `go_router` con una clase por ruta que implementa `AppRoute` |
| Persistencia | Drift + SQLite en `core/database`, `@UseRowClass(ThemeModel)` y repositorio reactivo |
| Modelos | Clases `final` inmutables, `copyWith` manual o generado; sin Freezed |
| Tests | `flutter_test` disponible; `test/` todavía vacío |

## 1. Los tres contenedores

La división no es por tipo de archivo, es **por dueño y por uso**.

| Contenedor | Qué contiene | Quién lo usa |
|---|---|---|
| `features/<feature>/` | Negocio de **una** funcionalidad: dominio, infraestructura y presentación | Solo esa feature |
| `core/` | Código **compartido** o sin dueño de feature: base de datos, l10n, extensiones, constantes, estados base | El resto del proyecto |
| `app/` | **Composición**: `main` → `bootstrap` → `App`, DI, router e instanciación de servicios | Nadie: es el punto de entrada |

Frase guía: **`app/` arma, `core/` presta, `features/` decide.**

Para decidir dónde va algo, en este orden:

1. ¿Pertenece a una funcionalidad? → `features/<feature>/`.
2. ¿La usan varias features y no es negocio? → `core/`.
3. ¿Es arranque, DI, navegación o configuración global? → `app/`.

**La base de datos va en `core/database/`.** Es compartida por todos los repositorios: no va en `app/` (ese directorio solo compone) ni dentro de una feature (la usan todas).

## 2. Dirección de dependencias

| Dependencia | Estado | Nota |
|---|---|---|
| `app → core`, `app → features` | Permitida | El composition root arma con piezas concretas |
| `features → core` | Permitida | Uno de los usos principales de `core/` |
| `features → app` | **Prohibida** | Ninguna feature debe importar el composition root |
| `core → app`, `core → features/*/presentation` | **Prohibida** | `core/` no conoce la UI ni el arranque |
| `core → features/*/domain` o tablas | Permitida por diseño de Drift | `@DriftDatabase` debe enumerar todas las tablas en tiempo de compilación |

La excepción de Drift es intencional: la clase raíz de la base de datos tiene que importar los `Table` de cada feature. No es una violación arquitectónica; es un requisito del generador.

**Regla interna de cada feature:** `presentation` depende de `domain`; `infrastructure` implementa los contratos de `domain`; `domain` no conoce a ninguna de las otras capas. Ver la desviación conocida en la sección 10.

## 3. Estructura real de `lib/`

```
lib/
├── main.dart                                  # main() → bootstrap() → App
├── app/
│   ├── app.dart                               # MaterialApp.router, tema y MultiBlocProvider
│   ├── bootstrap.dart                         # WidgetsFlutterBinding + configureDependencyInjection()
│   ├── di/
│   │   ├── injector.dart                      # GetIt + @InjectableInit
│   │   └── injector.config.dart               # Generado: no editar
│   └── routing/
│       ├── app_router.dart                    # GoRouter, AppRoute, rootNavigatorKey
│       └── routes/{home,onboarding}.dart      # Implementaciones de AppRoute
├── core/
│   ├── constants/theme.dart                   # Defaults kTheme* (id, modo, esquema, densidad)
│   ├── database/
│   │   ├── app_database.dart                  # AppDatabase @singleton, schemaVersion 1
│   │   ├── app_database.g.dart                # Generado: no editar
│   │   ├── connection.dart                    # LazyDatabase sobre db.sqlite
│   │   └── schemas/app_database/              # Snapshots del esquema
│   ├── extensions/build_context.dart          # extension L10n → context.t
│   ├── generics/
│   │   ├── base_state.dart                    # BaseState<T>: data / lastData / error
│   │   ├── base_default_state.dart            # BaseDefaultState<T> + dataLastOrDef
│   │   └── error_state.dart                   # ErrorState: code + message
│   └── l10n/
│       ├── app_en.arb                         # Plantilla
│       ├── app_es.arb
│       └── app_localizations*.dart             # Generado por gen-l10n: no editar
└── features/
    ├── home/presentation/home_page.dart
    └── theme/
        ├── domain/model/theme_model.dart
        ├── domain/repository/theme_repository.dart
        ├── infrastructure/tables/theme_table.dart
        ├── infrastructure/repositories/theme_repository_impl.dart
        └── presentation/cubit/{app_theme_cubit,app_theme_state}.dart
```

## 4. Arranque e inyección de dependencias

`main()` llama a `bootstrap()` y lanza `App`. `bootstrap()` inicializa `WidgetsFlutterBinding` y llama a `configureDependencyInjection()`; **no crea la base de datos**, eso lo hace el DI.

`App` expone los BLoCs/Cubits globales con `MultiBlocProvider` y envuelve `MaterialApp.router` en un `BlocBuilder<AppThemeCubit, AppThemeState>` para reconstruir el tema cuando cambia el estado.

`injector.dart` define `getIt` y `@InjectableInit()`. En `build.yaml`, `auto_register: true` con patrones `Bloc$|Cubit$` y `_bloc$|_cubit$` registra automáticamente todo Cubit/BLoC que siga la convención. Los registros actuales son:

- `AppDatabase` como `@singleton`.
- `ThemeRepositoryImpl` como `@Singleton(as: ThemeRepository)`.
- `AppThemeCubit` como `@singleton`, recibiendo `ThemeRepository` por constructor.

`injector.config.dart` es generado: no se edita a mano.

## 5. Navegación

`app/routing/app_router.dart` define `GoRouter` con `rootNavigatorKey` compartida y `initialLocation: homeRoute.path`. Cada ruta es una clase que implementa `AppRoute` (`path`, `name`, `page`, y `route()` que devuelve un `GoRoute` con hijos opcionales).

Para agregar una ruta: crear `app/routing/routes/<nombre>.dart`, extender `AppRoute`, exportar una instancia `final` y agregarla a la lista `routes` de `app_router.dart`.

## 6. Estado, modelos y mappeo

- `ThemeModel` (`domain/model`) es inmutable, usa `@copyWith` y `Equatable`, y no necesita mapper: `@UseRowClass(ThemeModel)` lo construye directamente desde la fila de Drift.
- `AppThemeState` (`presentation/cubit`) envuelve un `BaseDefaultState<ThemeModel>`, declara `props` con todos sus campos, `copyWith` y `withTheme`.
- `BaseState`, `BaseDefaultState` y `ErrorState` viven en `core/generics/` y son reutilizables por cualquier feature. `withData` / `withError` preservan `lastData` y limpan `error`.

No se crean mappeos para operaciones CRUD triviales. Hoy no hay ninguno: `@UseRowClass` cubre la frontera dominio ↔ Drift. El límite que podría justificar uno es dominio ↔ tipos de UI, porque `ThemeModel` ya usa `ThemeMode` y `FlexScheme`; esa dependencia está registrada como desviación en la sección 10.

## 7. Persistencia (implementada)

| Pieza | Ubicación | Responsabilidad |
|---|---|---|
| `AppDatabase` | `core/database/app_database.dart` | `@singleton`, `@DriftDatabase(tables: [ThemeEntity])`, `schemaVersion => 1` |
| `openConnection()` | `core/database/connection.dart` | `LazyDatabase` sobre `db.sqlite` en documentos, `NativeDatabase.createInBackground` |
| `ThemeEntity` | `features/theme/infrastructure/tables/theme_table.dart` | Tabla con `@UseRowClass(ThemeModel)`; define también `VisualDensityType` |
| `ThemeRepository` | `features/theme/domain/repository/` | Contrato: `watchTheme()` y `setTheme(ThemeModel)` |
| `ThemeRepositoryImpl` | `features/theme/infrastructure/repositories/` | `watchSingle()` e `insertOnConflictUpdate` sobre `AppDatabase` |
| `AppThemeCubit` | `features/theme/presentation/cubit/` | Escucha `watchTheme()` y emite estado; `changeTheme(shouldSync: true)` persiste |

`onCreate` crea las tablas y siembra una única fila con las constantes `kTheme*`. `build.yaml` apunta `drift_dev` a `lib/core/database/app_database.dart` con `schema_dir: lib/core/database/schemas`. Los snapshots se generan con `dart run build_runner build`.

**Pendientes de la estrategia de migración:**

- No hay `onUpgrade`: al subir `schemaVersion`, el comportamiento por defecto borra y recrea las tablas, con pérdida de datos.
- No hay `beforeOpen` con `PRAGMA foreign_keys = ON`, necesario cuando aparezcan relaciones.
- `VisualDensityType.fromDensity(kThemeVisualDensity)` siembra `standard`, mientras `ThemeModel` defaulta a `system`; ambos mapean al mismo `VisualDensity.standard` y `firstWhere` encuentra `standard` primero.

## 8. Localización

`l10n.yaml` define `lib/core/l10n` como directorio de ARB, `app_en.arb` como plantilla y `app_localizations.dart` como salida. Idiomas actuales: `en` y `es`. Todo texto nuevo se agrega en **ambos** ARB. `core/extensions/build_context.dart` expone `context.t`, de modo que la UI no depende de la clase generada. `l10n_unstranslated.json` registra las cadenas pendientes.

## 9. Cómo agregar una feature

1. Crear `lib/features/<feature>/` con las capas que correspondan: `domain/model`, `domain/repository`, `infrastructure/{tables,repositories}`, `presentation/{cubit,pages,widgets}`.
2. Definir el modelo inmutable en `domain/model`, sin importar paquetes de UI ni de infraestructura.
3. Declarar el contrato del repositorio en `domain/repository` y su implementación en `infrastructure`.
4. Si la feature define tablas Drift, registrarlas en `@DriftDatabase` de `core/database/app_database.dart`.
5. Nombrar el Cubit/BLoC con sufijo `Cubit`/`Bloc` y el archivo con `_cubit.dart`/`_bloc.dart` para el auto-registro.
6. Registrar la ruta en `app/routing/routes` y en la lista de `app_router.dart`.
7. Agregar los textos a `app_en.arb` y `app_es.arb`.
8. Acompañar la feature con tests en `test/features/<feature>/`.

## 10. Desviaciones conocidas

| Elemento | Situación |
|---|---|
| `ThemeModel` importa `material_ui`, `flex_color_scheme` y `VisualDensityType` desde `infrastructure/tables` | El dominio hoy depende de UI y de infrastructure. Mover `VisualDensityType` a `domain/model` es el primer paso para corregirlo |
| `MigrationStrategy` sin `onUpgrade` y sin `beforeOpen` | Ver sección 7 |
| `test/` vacío | Sin cobertura todavía, pese a tener `flutter_test` |

## 11. Qué evitamos deliberadamente

| Componente | Postura |
|---|---|
| Base de datos en `app/` o en una feature | No: es compartida, va en `core/database/` |
| `features → app` | No |
| `core → app` o `core → presentation` | No |
| Mappers para CRUD trivial | No; `@UseRowClass` construye el modelo desde la fila |
| Use case por operación CRUD | No |
| `BaseRepository<T>` genérico | No |
| Inyección manual de cada Cubit/BLoC | No; auto-registro por convención |
| Copias del estado en la UI | No; la UI observa el Cubit |
| Freezed | No; se usa `@copyWith` |
| Editar archivos generados a mano | No |

## Checklist de revisión

- [ ] La feature nueva no modifica otras features ni `app/`.
- [ ] Ninguna feature importa `app/`; `core/` no importa `app/` ni `presentation`.
- [ ] Los modelos de dominio son inmutables y no importan Flutter ni infrastructure.
- [ ] La base de datos compartida sigue en `core/database/`.
- [ ] Un cambio de `schemaVersion` incluye `onUpgrade`.
- [ ] El Cubit/BLoC sigue la convención de nombre para el auto-registro.
- [ ] La ruta está registrada en `app_router.dart` y los textos en ambos ARB.
- [ ] Los archivos generados no se editan a mano.
- [ ] Hay tests que ejercitan la feature desde su interfaz pública.

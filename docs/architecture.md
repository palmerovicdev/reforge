# Arquitectura de ReForge

ReForge es una aplicación Flutter **offline-first** de entrenamiento. La arquitectura es **feature-first con separación interna por capas**: cada funcionalidad es dueña de su modelo, su lógica y su presentación, mientras que `app/` y `core/` concentran la infraestructura común (arranque, inyección de dependencias, navegación, tema, localización y extensiones).

La intención es mantener una sola fuente de verdad para el estado, modelos inmutables, dependencias explícitas y el mínimo código generado posible.

> **Estado del documento:** describe lo que existe hoy en `lib/`. La sección [9. Persistencia: estado actual y dirección](#9-persistencia-estado-actual-y-dirección) separa claramente lo implementado de la dirección prevista.

## Resumen rápido

| Tema                      | Decisión en ReForge                                                                                    |
|---------------------------|--------------------------------------------------------------------------------------------------------|
| Organización              | Feature-first, con capas `domain / application / infrastructure / presentation` dentro de cada feature |
| Estado                    | `flutter_bloc`: `Cubit` para estado simple, `Bloc` cuando haya eventos y streams                       |
| Inyección de dependencias | `get_it` + `injectable`, con auto-registro de BLoCs y Cubits por convención de nombre                  |
| Navegación                | `go_router` con una clase por ruta que extiende `AppRoute`                                             |
| Modelos                   | Clases `final` inmutables; `Equatable` en los estados; `@CopyWith()` de `analyzer_kit_annotation`      |
| Tema                      | `flex_color_scheme` + `ThemeCubit`                                                                     |
| Localización              | `gen-l10n` con archivos ARB en `core/l10n`; acceso mediante `context.t`                                |
| Persistencia              | Hoy solo estado en memoria; ver [sección 9](#9-persistencia-estado-actual-y-dirección)                 |
| Tests                     | `flutter_test` disponible; la carpeta `test/` aún está vacía                                           |

## 1. Principios

1. **Feature-first.** El código se agrupa por funcionalidad, no por tipo de archivo. Agregar una feature no obliga a tocar otras features.
2. **Una sola fuente de verdad.** El estado lo posee el BLoC/Cubit; la UI lo observa y no mantiene copias paralelas.
3. **Modelos inmutables.** Constructores `const` y campos `final`. El estado se reemplaza con `copyWith`, nunca se muta.
4. **Dominio sin dependencias de framework.** Los modelos de dominio no importan Flutter, Drift ni paquetes de UI.
5. **Capa de aplicación solo cuando aporta valor.** Se crea para orquestar varias operaciones, no para envolver una sola llamada a un repositorio.
6. **Sin abstracciones prematuras.** No hay `BaseRepository<T>` genérico ni DAOs creados "por si acaso".
7. **Generación de código mínima.** Solo `injectable`, `gen-l10n` y `@CopyWith()`. Freezed no está entre las dependencias del proyecto.

## 2. Capas

Cada feature puede tener estas capas; se incluyen solo las que necesita:

| Capa            | Responsabilidad                                                            |
|-----------------|----------------------------------------------------------------------------|
| Presentation    | Pages, widgets, BLoCs y Cubits. Estado observable y eventos de UI.          |
| Application     | Orquestación de operaciones complejas. Opcional.                            |
| Domain          | Modelos inmutables y contratos de repositorio. Sin dependencias externas.   |
| Infrastructure  | Implementaciones de repositorios, tablas, DAOs y acceso a datos.            |

`app/` y `core/` son transversales y no pertenecen a ninguna feature:

- `app/`: arranque, DI, router y código generado.
- `core/`: localización, extensiones, tema, errores y widgets compartidos.

**Regla de dependencia:** `presentation` puede depender de `domain` y `application`; `infrastructure` implementa los contratos de `domain`; `domain` no conoce a ninguna de las otras capas.

## 3. Estructura de directorios

```
lib/
├── main.dart                          # Entrada: DI + MultiBlocProvider + App
│
├── app/
│   ├── app.dart                       # MaterialApp.router, tema y localización
│   ├── di/
│   │   ├── injector.dart              # GetIt + @InjectableInit
│   │   └── injector.config.dart       # Generado por injectable (no editar)
│   └── routing/
│       ├── app_router.dart            # GoRouter, AppRoute y rootNavigatorKey
│       └── routes/
│           ├── home.dart
│           └── onboarding.dart
│
├── core/
│   ├── extensions/build_context.dart  # extension L10n → context.t
│   └── l10n/
│       ├── app_en.arb                 # Plantilla de textos
│       ├── app_es.arb
│       └── app_localizations*.dart    # Generado por gen-l10n (no editar)
│
└── features/
    └── theme/                         # Feature de referencia
        ├── domain/model/
        │   └── theme_model.dart       # ThemeModel, VisualDensityType
        ├── application/mappers/
        │   └── theme_mapper.dart      # Dominio ↔ presentación
        └── presentation/cubit/
            ├── theme_cubit.dart
            └── theme_state.dart
```

## 4. Arranque e inyección de dependencias

`main.dart` configura DI antes de iniciar la app, expone los BLoCs globales con `MultiBlocProvider` y entrega el control a `App`.

`configureDependencyInjection()` llama a `getIt.init()`, generada por `injectable`. En `build.yaml` el builder está configurado con `auto_register: true` y los patrones `Bloc$|Cubit$` / `_bloc$|_cubit$`, por lo que **todo BLoC o Cubit cuyo nombre y archivo sigan esa convención queda registrado automáticamente**. El resto de dependencias se registran con las anotaciones de `injectable` en `injector.dart`.

`App` envuelve `MaterialApp.router` en un `BlocBuilder<ThemeCubit, ThemeState>`: el tema de la app se reconstruye cuando cambia el estado, sin interpolación manual.

## 5. Navegación

`go_router` se configura en `app/routing/app_router.dart`. Cada ruta es una clase que implementa el contrato `AppRoute`, que define la ruta (`path`), su nombre (`name`), la construcción de su página y un método que la convierte en `GoRoute`, permitiendo rutas hijas.

El router es una lista explícita de rutas, con la ruta `home` como destino inicial y una `rootNavigatorKey` compartida. `HomeRoute` y `OnboardingRoute` son las implementaciones actuales.

Para agregar una ruta: crear `app/routing/routes/<nombre>.dart`, extender `AppRoute`, exportar una instancia `final` y registrarla en la lista `routes` de `app_router.dart`.

## 6. Estado, modelos y mappeo

La feature `theme` muestra el patrón a seguir:

- **`ThemeModel`** (`domain/model`) es inmutable y usa representaciones simples (`String`, enums propios como `VisualDensityType`). No importa Flutter ni paquetes de UI.
- **`ThemeState`** (`presentation/cubit`) usa los tipos que consume la UI: `ThemeMode`, `FlexScheme` y `VisualDensity`. Lleva `@CopyWith()` y `Equatable`, con `props` que incluyen todos sus campos.
- **`ThemeMapper`** (`application/mappers`) traduce entre ambos mundos: `fromThemeState` y `toThemeState`.

Este es el **único mappeo justificado hoy**: cruza la frontera entre un modelo de dominio serializable y un estado acoplado a `material_ui` / `flex_color_scheme`. No se crean mappeos para operaciones CRUD triviales, porque todavía no hay persistencia.

`ThemeCubit` expone una única operación para cambiar el modo de tema y emite un nuevo estado inmutable. La UI observa el estado del Cubit y solicita el cambio a través de él, sin manipular el estado directamente.

## 7. Internacionalización

`l10n.yaml` define `lib/core/l10n` como directorio de ARB, `app_en.arb` como plantilla y `app_localizations.dart` como archivo generado. Los idiomas soportados hoy son `en` y `es`.

Los textos nuevos se agregan en **ambos** ARB. `core/extensions/build_context.dart` expone una extensión sobre `BuildContext` que da acceso a las localizaciones desde cualquier widget, de modo que la UI no depende de la implementación generada.

El archivo `l10n_unstranslated.json` registra las cadenas pendientes de traducir.

## 8. Convenciones para agregar una feature

1. Crear `lib/features/<feature>/` con las capas que correspondan: `domain/model`, `domain/repositories`, `application`, `infrastructure`, `presentation/{blocs|cubits,pages,widgets}`.
2. Definir el modelo inmutable en `domain/model`, sin importar Flutter ni paquetes de infraestructura.
3. Si hay persistencia, declarar el contrato en `domain/repositories` y su implementación en `infrastructure`.
4. Nombrar el BLoC/Cubit con sufijo `Bloc`/`Cubit` y el archivo con `_bloc.dart`/`_cubit.dart` para que `injectable` lo registre solo.
5. Registrar la ruta en `app/routing/routes` y en la lista del router.
6. Agregar los textos a `app_en.arb` y `app_es.arb`.
7. Acompañar la feature con sus tests en `test/`.

## 9. Persistencia: estado actual y dirección

**Hoy:** ReForge no tiene base de datos. El tema se mantiene en `ThemeState` con valores por defecto en el constructor y se reinicia al relanzar la app. `pubspec.yaml` no incluye Drift, Hive ni otro motor de persistencia.

**Dirección prevista (no implementada):** para una app offline con relaciones, filtros y estadísticas, la opción alineada con esta arquitectura es SQLite + Drift:

| Necesidad                 | Approach previsto                                                              |
|---------------------------|--------------------------------------------------------------------------------|
| Una sola fuente de verdad | La base de datos local, con repositorios que exponen `Stream`                  |
| Modelos sin mappers       | `@UseRowClass` para construir los modelos de dominio directamente desde Drift  |
| Escrituras                | `Companion` generados; sin capa de `TaskEntity` / `TaskDto` / `TaskMapper`     |
| Configuraciones           | Una tabla tipada y reactiva (`watchSingle()`), en lugar de `SharedPreferences` |
| Datos sensibles           | `flutter_secure_storage` (Keychain / Android Keystore)                         |
| Migraciones               | `schemaVersion` + migraciones incrementales, foreign keys y transacciones      |
| Tests                     | SQLite en memoria y snapshots de esquemas anteriores                           |

La concesión de este enfoque es que el modelo de dominio y el esquema de persistencia comparten estructura. Si una entidad llega a necesitar una representación distinta, se introduce un mapper **solo para esa entidad**.

> No incorporar Drift a `pubspec.yaml` ni referenciarlo en código hasta que la capa de persistencia se implemente de verdad.

## 10. Tests

`flutter_test` está disponible como dependencia de desarrollo, pero `test/` está vacío. La estrategia propuesta:

- **Unit tests:** modelos, mappeos y lógica de BLoC/Cubit con dependencias simuladas.
- **Widget tests:** páginas y widgets con el BLoC inyectado.
- **Persistencia (cuando exista):** base de datos SQLite en memoria, sin tocar datos reales.

Los tests de una feature viven en `test/features/<feature>/` y deben usar la interfaz pública (BLoC/Cubit y repositorio), no detalles de infraestructura.

## 11. Qué evitamos deliberadamente

| Componente                           | Postura                                                               |
|--------------------------------------|-----------------------------------------------------------------------|
| Entidades de dominio inmutables      | Sí                                                                    |
| Contratos de repositorio en `domain` | Sí, cuando haya persistencia                                          |
| Implementaciones en `infrastructure` | Sí                                                                    |
| Mappers                              | Solo en la frontera dominio ↔ presentación (hoy, `theme_mapper.dart`) |
| Use case por operación CRUD          | No                                                                    |
| DAOs por tabla                       | Solo cuando las consultas sean complejas o reutilizables              |
| `BaseRepository<T>` genérico         | No                                                                    |
| Data sources que solo delegan        | No                                                                    |
| Freezed para todos los modelos       | No; se usa `@CopyWith()`                                              |
| Inyección manual de cada BLoC/Cubit  | No; auto-registro por convención                                      |
| Copias del estado en la UI           | No; la UI observa el BLoC/Cubit                                       |

## Checklist rápida

- [ ] La feature nueva no modifica otras features.
- [ ] Los modelos de dominio son inmutables y no importan Flutter.
- [ ] El BLoC/Cubit sigue la convención de nombre para el auto-registro.
- [ ] La ruta está registrada en `app_router.dart`.
- [ ] Los textos están en `app_en.arb` y `app_es.arb`.
- [ ] Los archivos generados (`injector.config.dart`, `app_localizations*.dart`) no se editan a mano.
- [ ] Hay tests que ejercitan la feature desde su interfaz pública.

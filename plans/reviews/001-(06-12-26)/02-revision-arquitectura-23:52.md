# 02 · Revisión de arquitectura — ReForge

- **Fecha:** 06-12-2026 23:52
- **Alcance:** `lib/` y `test/` completos en `HEAD 0f2f41a`, contrastados con `docs/architecture.md`, `AGENTS.md`, `pubspec.yaml` y `build.yaml`, más las fuentes de `drift` 2.35.4, `flutter_bloc` 9.1.2 y `bloc_concurrency` 0.3.1 en el pub-cache.
- **Verificación ejecutada:** `flutter analyze` sin errores (2 infos en archivos generados) y `flutter test` con 38 tests aprobados.
- **Relación con la revisión anterior:** reemplaza el estado de `plans/reviews/001-(06-12-26)/01-revision-arquitectura-17:30.md`. Tres commits posteriores (`f91fb24`, `49bbe27`, `0f2f41a`) resolvieron `ErrorState`, el manejo silencioso de errores y la ausencia de tests. Los hallazgos estructurales de esa revisión (migraciones, ciclo dominio↔infraestructura, ubicación del tema y propiedad del Bloc) siguen abiertos; el mecanismo cambió de Cubit a Bloc y agrega matices nuevos.

---

## 1. Flujo actual de punta a punta

Hoy ReForge tiene una sola funcionalidad real: **el tema visual**. Todo lo demás es andamiaje.

### Arranque e inyección de dependencias

```
main()                                  lib/main.dart:6-9
 └─ bootstrap()                          lib/app/bootstrap.dart:4-10
     ├─ WidgetsFlutterBinding.ensureInitialized()
     └─ configureDependencyInjection()   getIt.init() generado
          AppDatabase          singleton, abre SQLite en el primer uso
          ThemeRepositoryImpl  singleton, implementa ThemeRepository
          AppThemeBloc         singleton, recibe ThemeRepository
 └─ runApp(App())
```

`lib/app/di/injector.config.dart:30-36` registra los tres como singleton. `build.yaml:9-14` hace que `injectable` registre automáticamente cualquier `Bloc`/`Cubit` cuyo archivo termine en `_bloc.dart`/`_cubit.dart`; por eso `AppThemeBloc` no necesita una anotación de registro explícita.

### Montaje de la UI

```
App                                      lib/app/app.dart:16-22
 └─ MultiBlocProvider
     └─ BlocProvider(create: (_) => getIt<AppThemeBloc>())
         └─ _BuildApp                    lib/app/app.dart:25-82
             └─ BlocBuilder<AppThemeBloc, AppThemeState>
                 └─ MaterialApp.router(theme, darkTheme, themeMode)
```

`_BuildApp` arma `FlexThemeData.light` y `FlexThemeData.dark` (unos 15 parámetros cada uno) dentro de `build`.

### Flujo del tema (dos caminos)

```
SQLite: tabla theme_table, una fila con id = 1
   │  select(...).watchSingle()          theme_repository_impl.dart:14-18
   ▼
Stream<ThemeModel>                       ThemeRepository (contrato de dominio)
   │  listen(...) → add(ChangeThemeEvent(theme))   app_theme_bloc.dart:23-27
   ▼
AppThemeState { BaseDefaultState<ThemeModel> }    app_theme_state.dart:6-23
   │
   ├─ BlocBuilder  → MaterialApp (tema claro/oscuro/sistema)
   └─ HomePage     → dos FAB que cambian ThemeMode  home_page.dart:47-83

Camino A (preview):  FAB "+"  → ChangeThemeEvent(shouldSync: false)
                              → emit(state.withTheme(...))          app_theme_bloc.dart:57-64
Camino B (guardar):  FAB "💾" → ChangeThemeEvent(shouldSync: true)
                              → repository.setTheme(...) → emit(...) app_theme_bloc.dart:90-104
                              → Drift emite la fila → vuelve al inicio del flujo
```

### Flujo del error

```
excepción en setTheme / en el stream
   │
   ├─ mapException(error, stack)          core/error/exceptions/exception_mapper.dart:11-131
   ▼
AppException { code, tag, cause, stackTrace }   core/error/exceptions/app_exception.dart:14-32
   │  se guarda en BaseState.error        app_theme_bloc.dart:68-79
   ▼
HomePage: BlocListener → SnackBar(context.t.messageFor(error.tag))   home_page.dart:19-41
```

Detalle importante: los mensajes se resuelven por `tag`, no por `code`. El `code` numérico se conserva pero nadie lo lee fuera de los tests.

---

## 2. Hallazgos explicados

### ~~2.1 El snapshot del esquema no describe la tabla real, no hay migración y no hay test que lo detecte~~

**Qué pasa hoy.** La tabla declara `id` como entero (`theme_table.dart:8`), el código generado también (`app_database.g.dart:15-23`, `DriftSqlType.int`), pero el snapshot versionado del esquema v1 dice que `id` es texto: `"moor_type": "string"` en `drift_schema_v1.json:19-27` y `"id" TEXT NOT NULL` en la SQL fija de la línea 106. El snapshot tiene fecha del 5 de diciembre 08:26; el `.g.dart` del 5 de diciembre 19:18. Es decir, la tabla cambió al menos una vez **sin subir `schemaVersion`** (`app_database.dart:19` sigue en 1), y el snapshot quedó representando un estado intermedio que nunca fue el definitivo.

A esto se suma que `AppDatabase` solo define `onCreate` (`app_database.dart:23-37`). Sin `onUpgrade`, drift 2.35.4 no borra nada: lanza una excepción (`drift-2.35.4/lib/src/runtime/query_builder/migration.dart:19-24`). `docs/architecture.md:138` afirma lo contrario ("borra y recrea las tablas, con pérdida de datos"), así que el documento fuente de verdad describe un modo de falla que no existe.

Tampoco hay `beforeOpen` (verificado por búsqueda), ni `PRAGMA foreign_keys = ON`, ni un test de esquema. La base vive en `getApplicationDocumentsDirectory()` (`connection.dart:12`), que en iOS entra en respaldos de iCloud junto con sus archivos WAL/SHM.

**Por qué importa.** El snapshot es la línea base de toda migración futura. Quien escriba el primer `onUpgrade` va a comparar contra una tabla que dice `TEXT` donde la base real tiene `INTEGER`: el paso de migración será incorrecto o directamente imposible de verificar. Y como no hay test que abra una base vieja con el código nuevo, el error no aparece hasta que un usuario actualiza y la app no abre. La ruta en Documents agrega un riesgo de restauración inconsistente en iOS. Todo esto aplica al único dato persistente que existe hoy: el tema.

**Opciones.**

- **A) Regenerar el snapshot v1 desde el código actual, agregar verificación de esquema y migrar la base a Application Support.**
  - Costo: bajo (regenerar, un test de esquema, cambiar una línea de `connection.dart`).
  - Contrapartida: si ya hay instalaciones con el archivo anterior, hay que decidir si se mueve o se acepta perder el tema guardado.
- **B) Tratar la v1 como intocable y crear una v2 con `onUpgrade` que arregle el tipo.**
  - Costo: medio (escribir y testear un `onUpgrade` para una base que en la práctica nació bien).
  - Contrapartida: formaliza como real un esquema que probablemente nunca se distribuyó; agrega complejidad sin dato que proteger.
- **C) Dejarlo y arreglarlo cuando se cambie el esquema por otro motivo.**
  - Costo: cero hoy.
  - Contrapartida: el primer cambio de esquema se hace con una línea base falsa y sin red de seguridad.

**Recomendación: A si no hay builds instalados con datos; B en cuanto exista uno.** El criterio es concreto: ¿alguna instalación que importe ejecutó el esquema actual en un dispositivo? Si la respuesta es no, la v1 correcta es la que crea `createAll` hoy y el snapshot debe reflejarla. Si es sí, el snapshot debe describir lo que se distribuyó y el arreglo va en una v2 con migración probada. En ambos casos, la corrección de `docs/architecture.md:138` entra en el mismo cambio, y a partir de aquí cualquier edición de tablas sube `schemaVersion`.

---

### 2.2 ~~El tema tiene dos dueños y el botón de guardar no guarda lo que se ve~~

**Qué pasa hoy.** El Bloc se suscribe al stream de Drift (`app_theme_bloc.dart:23-27`) y, al mismo tiempo, el camino de preview emite un estado que no pasó por la base (`app_theme_bloc.dart:57-64`). Cualquier emisión del stream —incluida la que provoca una escritura propia— reemplaza ese estado con `ChangeThemeEvent(theme)` y `shouldSync = false`.

El detalle más visible está en `HomePage`: los dos FAB calculan el mismo "siguiente modo" desde el estado actual (`home_page.dart:52-61` y `66-75`).

```
estado actual: system (0)
FAB "+"   → preview de light (1), no persiste
FAB "💾"  → theme = light (1) → calcula dark (2) → persiste dark
```

Es decir: después de previsualizar, el botón de guardar persiste **el modo siguiente**, no el que el usuario está viendo. El preview tampoco tiene forma de fijarse: si la base emite por cualquier motivo, el borrador desaparece sin aviso y no hay campo en el estado que distinga "guardado" de "borrador".

**Por qué importa.** El usuario ve un resultado y la app guarda otro. Además, la UI está decidiendo la transformación del estado (`theme.copyWith(...)`) y enviándola como evento; la capa de presentación lógica pierde la regla de negocio. Con una sola pantalla es un bug de dos líneas; con el roadmap completo (`tools/raw_docs/mobile-feature-inventory-roadmap.md`, 15 áreas funcionales) cada pantalla que ajuste preferencias va a repetir el patrón.

**Opciones.**

- **A) Un solo camino: siempre persistir.** El Bloc expone `setThemeMode(ThemeMode)`; escribe y el stream confirma. Se eliminan el evento de preview y uno de los dos FAB.
  - Costo: bajo (dos métodos, dos botones menos).
  - Contrapartida: no existe "probar sin guardar"; para un ajuste de tema no hace falta.
- **B) Borrador explícito en el estado.** `saved` y `draft` separados; la UI muestra `draft`, el stream actualiza `saved` y "guardar" promueve el borrador.
  - Costo: medio (estado más grande, reglas de merge, tests).
  - Contrapartida: solo se justifica si el producto pide previsualizar y cancelar.
- **C) Dejarlo como está.**
  - Costo: cero hoy.
  - Contrapartida: el bug de guardar el modo equivocado queda, y el borrador sigue perdiéndose en silencio.

**Recomendación: A.** El criterio es que si el único efecto de un cambio es persistirlo, no hay motivo para mantener dos fuentes de verdad. B pasa a ser la opción correcta el día que exista un requisito real de "previsualizar sin aplicar", con su caso de uso escrito. Regla derivada para toda feature: la UI envía intenciones (`setThemeMode`), nunca estados completos.

---

### 2.3 La concurrencia está repartida en dos pipelines y `restartable` descarta emisiones

**Qué pasa hoy.** `ChangeThemeEvent` usa `restartable()` (`app_theme_bloc.dart:29-32`), mientras `RetryThemeSyncEvent` y `ErrorEvent` usan `sequential()` en pipelines separados (`:34-42`). `_syncTheme` espera la escritura y emite después del `await` (`:96-99`) sin comprobar `emit.isDone`.

La documentación de `bloc_concurrency` 0.3.1 es explícita en `lib/src/restartable.dart`: al cancelar un handler pendiente, las emisiones posteriores se ignoran, pero **la operación de E/S pendiente sigue hasta completarse**, y recomienda comprobar `emit.isDone` en cada frontera asíncrona. Además, cada handler registrado corre en su propio pipeline y no se coordina con los demás.

**Por qué importa.** Tres consecuencias concretas:

1. Dos toques rápidos en "guardar" producen dos `setTheme` que no se cancelan y pueden completarse en orden inverso: la base termina con el primero y el estado muestra el segundo.
2. El `emit` del handler cancelado se descarta; el estado que el usuario ve puede quedar desactualizado hasta que Drift emita.
3. Un `ErrorEvent` encolado puede ejecutarse **después** de una escritura posterior exitosa y volver a pintar un error que ya no corresponde, con la acción de reintento calculada por `_failedTheme`, que es otro estado fuera del Bloc.

No hay ningún test que cubra concurrencia: el test del Bloc nunca escribe en el `StreamController` (`app_theme_bloc_test.dart:12-32`), así que el camino que origina más de la mitad de los estados no se ejercita.

**Opciones.**

- **A) Un solo pipeline serializado y guardas explícitas.** Unificar `ChangeThemeEvent` y sus escrituras en `sequential()` o `droppable()`, comprobar `emit.isDone` después de cada `await` y mover `_failedTheme` al estado.
  - Costo: bajo (cambiar un transformer, dos guardas, un campo).
  - Contrapartida: serializar implica que una escritura lenta bloquea al siguiente evento; para un ajuste de tema es aceptable.
- **B) Sacar la escritura del handler.** El Bloc emite la intención; un caso de uso o el repositorio serializa las escrituras, y el stream de la base es la única fuente de estado.
  - Costo: medio (una pieza nueva).
  - Contrapartida: más indirección para una operación trivial hoy, pero es la forma que escala cuando haya varias escrituras que compitan.
- **C) Dejar `restartable` como está.**
  - Costo: cero hoy.
  - Contrapartida: escrituras fuera de orden y emisiones perdidas, sin test que lo detecte.

**Recomendación: A ahora, B cuando exista una segunda escritura que compita por el mismo dato.** El criterio para pasar a B es la aparición de dos operaciones que puedan solaparse sobre la misma fila. Hoy A elimina el riesgo con un cambio pequeño; `restartable` deja de usarse porque, como dice su propia documentación, no es para eventos con resultado inmediato.

---

### 2.4 La taxonomía de errores tiene un solo consumidor y algunos mapeos engañan

**Qué pasa hoy.** La infraestructura de errores es la parte más elaborada del proyecto: un `sealed class AppException` con subtipos (`core/error/exceptions/app_exception.dart`), 30 tags (`core/error/error_tag.dart`) y mensajes en dos idiomas (`error_tag_l10n.dart`). Pero:

- **Un solo consumidor.** `mapException` se usa únicamente en `AppThemeBloc` (dos lugares) y `messageFor` solo en `HomePage` (`home_page.dart:32`). `main.dart` y `bootstrap.dart` no instalan `FlutterError.onError`, `PlatformDispatcher.instance.onError` ni `runZonedGuarded` (verificado). Cualquier error fuera de esa escritura de tema —arranque, DI, routing, futuras features— no pasa por la taxonomía ni por la localización.
- **Un mapeo que miente.** `ThemeRepositoryImpl.watchTheme()` usa `watchSingle()` (`theme_repository_impl.dart:14-18`). Si la consulta no devuelve exactamente una fila, drift lanza `StateError('Expected exactly one element, but got N')` (`drift-2.35.4/lib/src/utils/single_transformer.dart:38-43`). `mapException` no contempla `StateError` y cae en `UnknownException` 9001 (`exception_mapper.dart:130`). El usuario ve "Ocurrió un error inesperado", cuando en realidad es un dato faltante o duplicado, y no hay acción de reintento porque `canRetryLastSync` es falso.
- **Código y tag parcialmente muertos.** `code` se escribe pero no se lee en `lib/` (solo en tests). El tag `ErrorTag.framework` existe y tiene mensaje, pero ningún mapeo lo produce.
- **La UI de error vive en una feature.** El `BlocListener` que muestra el SnackBar está en `HomePage` (`home_page.dart:19-41`); cualquier pantalla futura que escriba tendrá que copiar esas ~20 líneas o perder el aviso.
- **Trampa de `copyWith`.** `BaseState.copyWith` y `BaseDefaultState.copyWith` usan `error ?? this.error`, así que no permiten limpiar el error pasando `null`; solo `withData` lo hace. Hoy funciona porque el único camino de limpieza es `withData`, pero el próximo consumidor va a intentar `copyWith(error: null)` y el error va a seguir ahí.

**Por qué importa.** La inversión en errores tipados no rinde si el 90 % de los errores no pasa por ella, y un mapeo incorrecto es peor que ninguno: manda al usuario y al equipo a buscar el problema en el lugar equivocado. Con 15 áreas funcionales por delante, un presentador de errores por pantalla es deuda garantizada.

**Opciones.**

- **A) Cerrar el circuito completo.** Lectura tolerante del tema (`watchSingleOrNull()` + valores por defecto), mapeo explícito de `StateError` a un tag de datos, presentador global en `app/` que escuche los errores y decida SnackBar/acción, y definir si `code` se registra en logs/telemetría o se elimina.
  - Costo: medio (una pieza nueva en `app/` y ajustes en repositorio y mapper).
  - Contrapartida: el presentador global necesita una convención de "error activo" para no mostrar dos veces el mismo.
- **B) Solo corregir el mapper y la lectura.**
  - Costo: bajo.
  - Contrapartida: los errores de futuras pantallas siguen sin canal y cada una inventa su SnackBar.
- **C) Dejarlo.**
  - Costo: cero hoy.
  - Contrapartida: `framework` y `code` quedan como decoración y el caso "falta la fila" se diagnostica mal.

**Recomendación: A, empezando por la lectura tolerante y el mapeo de `StateError`.** El criterio para el presentador global es que exista una segunda pantalla que pueda fallar; el roadmap la garantiza, y el costo hoy es una clase y un listener en el composition root. La decisión sobre `code` es de producto/observabilidad y se resuelve en la sección 5.

---

### 2.5 El dominio sigue atado a la infraestructura y a Flutter, y dos valores de densidad no representan lo que dicen

**Qué pasa hoy.** `ThemeModel` importa `material_ui`, `flex_color_scheme` y `VisualDensityType` desde `features/theme/infrastructure/tables/theme_table.dart` (`theme_model.dart:3-6`), y la tabla importa el modelo para `@UseRowClass(ThemeModel)` (`theme_table.dart:4`). El ciclo dominio ↔ infraestructura sigue igual que en la revisión anterior.

Dentro de `VisualDensityType` hay dos problemas además del ciclo:

- `system` está definido como `VisualDensity.standard` (`theme_table.dart:34`). El nombre sugiere `VisualDensity.adaptivePlatformDensity`, que en escritorio devuelve `compact`; el valor, en cambio, es el mismo que `standard`. Peor: `fromDensity` recorre los valores en orden y `standard` aparece primero (`:40-44`), así que **nunca devuelve `system`**. Es un valor muerto con un nombre que induce a error.
- `spacious` usa `horizontal: VisualDensity.maximumDensity` y `vertical: VisualDensity.minimumDensity` (`:28-33`). En `material_ui` 1.11 esas constantes son `double` (4.0 y -4.0, `theme_data.dart:3316-3319`), así que la densidad resultante es (4, -4): más ancha en horizontal y más apretada en vertical. No es "espaciosa" en ningún eje de forma coherente.

Además, los valores persistidos dependen de los nombres de enum de terceros: drift genera `EnumNameConverter` para `ThemeMode`, `FlexScheme` y `VisualDensityType` (`app_database.g.dart:171-179`), o sea que la base guarda `"system"`, `"blackWhite"`, etc. Un renombre en Flutter o en `flex_color_scheme` deja filas ilegibles.

**Por qué importa.** Mientras el dominio importe UI e infraestructura, no se puede usar desde un isolate, un script o un comando de mantenimiento, y el grafo de dependencias deja de servir como mapa: un ciclo compila, pero ya no se puede razonar sobre el orden de capas. Los dos valores de densidad son defectos concretos: uno no se puede alcanzar y el otro produce un valor asimétrico, y ambos quedan persistidos como texto. El acoplamiento del formato almacenado a los nombres de enums de terceros convierte un breaking change de UI en una migración de datos.

**Opciones.**

- **A) Enum propio en dominio, sin Flutter, más mapper en presentación.** `VisualDensityType` pasa a `domain/model` sin `VisualDensity`; la presentación traduce a `VisualDensity`. `ThemeMode` y `FlexScheme` se reemplazan por enums propios con código estable para persistir.
  - Costo: medio-alto (mapper, cambio de formato persistido, seed, tests).
  - Contrapartida: una capa de traducción más y una migración de datos si ya hay instalaciones.
- **B) Mover solo `VisualDensityType` al dominio y corregir `system`/`spacious`.**
  - Costo: bajo.
  - Contrapartida: rompe el ciclo, pero el dominio sigue dependiendo de Flutter y de `flex_color_scheme`, y el formato persistido sigue atado a sus nombres.
- **C) Documentarlo como desviación y seguir.**
  - Costo: cero.
  - Contrapartida: el patrón se copia en cada modelo nuevo.

**Recomendación: B ahora, A cuando exista un segundo consumidor de `ThemeModel` fuera de la UI.** B elimina el problema estructural real (el ciclo) y los dos defectos de densidad con muy poco trabajo. A se justifica en cuanto el modelo tenga que leerse fuera de Flutter o el formato persistido deba sobrevivir a un cambio de `flex_color_scheme`; el criterio para pagar la migración es la primera instalación con datos que importen, no una preferencia estética. Al mover el enum, `core/constants/theme.dart` puede dejar de importar Flutter para definir la densidad.

---

### 2.6 El tema es configuración global modelada como feature

**Qué pasa hoy.** `HomePage` importa el Bloc, el evento y el estado de otra feature (`home_page.dart:5-7`). `AppThemeBloc` se provee en la raíz (`app.dart:16-22`). `docs/architecture.md` define `features → app` prohibido y `core → presentation` prohibido, pero **no dice nada de feature → feature** (sección 2). El único límite hoy es la convención, y la primera pantalla ya lo cruzó.

**Por qué importa.** El tema no es negocio de una funcionalidad: es configuración global que todas las pantallas leen. Si cada feature importa el Bloc ajeno, cambiar su API rompe pantallas que no deberían enterarse, y el grafo se vuelve una maraña en cuanto el roadmap agregue las áreas de ajustes y perfil (`tools/raw_docs/mobile-feature-inventory-roadmap.md`, F01). La regla ausente es la causa raíz: sin una prohibición explícita, el camino más corto siempre gana.

**Opciones.**

- **A) Mover el tema a `app/theme/`.** Dominio propio, Bloc y provider en el composition root, que ya es dueño de `MaterialApp`.
  - Costo: medio (mover archivos y actualizar imports).
  - Contrapartida: `app/` crece; hay que vigilar que no se convierta en depósito de negocio.
- **B) Moverlo a `core/settings/`.** Infraestructura compartida sin negocio de feature.
  - Costo: medio.
  - Contrapartida: `core` tendría estado de UI, que hoy tiene prohibido; habría que ajustar la regla de `core → presentation`.
- **C) Dejarlo como feature y agregar la regla "ninguna feature importa presentation de otra".**
  - Costo: bajo (una regla y un caso de excepción documentado).
  - Contrapartida: el tema queda como excepción permanente, o se incumple desde el día uno.

**Recomendación: A, y agregar la regla a `docs/architecture.md` con independencia de la opción elegida.** El criterio que decide es el uso: si más de una feature lo lee y no contiene reglas de negocio, no es una feature. Si mañana el tema incluye perfiles, sincronización o migración de preferencias, deja de aplicar A y corresponde una feature real con contrato explícito.

---

### 2.7 `core/database` es dueño del seed y de los defaults de una feature

**Qué pasa hoy.** `AppDatabase` importa las constantes del tema (`app_database.dart:6`), el modelo y la tabla de la feature (`:8-9`), y en `onCreate` inserta una fila con `kTheme*` (`:24-36`). A su vez, `core/constants/theme.dart` es un archivo de `core` que contiene valores exclusivos de la feature tema: id, esquema, modo, densidad, banderas.

La excepción de Drift permite que `core` importe tablas y dominio de features, y está bien documentada. El problema no es el import: es que la base compartida ejecuta la inicialización y conoce los defaults de cada feature.

**Por qué importa.** Cada feature nueva con tabla va a agregar su import, su seed y sus valores por defecto a `app_database.dart`. Con 15 áreas funcionales por delante, ese archivo se convierte en el punto donde se tocan todas las features a la vez: cualquier cambio de una feature modifica el archivo compartido, y un error en el seed de una afecta el arranque de todas. Además, `core` empieza a decidir valores de negocio (qué tema inicial tiene la app) que pertenecen a la feature.

**Opciones.**

- **A) `beforeOpen` idempotente + inicializador por feature.** `AppDatabase` enumera tablas (lo exige Drift) pero no conoce defaults; cada feature expone una función de seed idempotente que `app/` registra o invoca.
  - Costo: medio (una pieza de registro y mover el seed).
  - Contrapartida: el arranque necesita un orden explícito de inicialización.
- **B) Mantener el seed en `onCreate` hoy y moverlo cuando llegue la segunda tabla.**
  - Costo: cero hoy.
  - Contrapartida: la segunda tabla se agrega copiando el patrón, y después el refactor es más caro.
- **C) Mover las constantes a la feature y dejar el seed en `AppDatabase`.**
  - Costo: bajo.
  - Contrapartida: mejora la propiedad de los defaults, pero la base compartida sigue conociendo cada feature.

**Recomendación: C ahora y A cuando aparezca la segunda tabla.** Mover `kTheme*` a `features/theme/domain` resuelve la violación de propiedad con muy poco trabajo y sin cambiar el arranque. A se vuelve obligatorio cuando `app_database.dart` tenga que conocer más de una feature; el criterio es la segunda tabla, no una preferencia de diseño.

---

### 2.8 El Bloc singleton sigue teniendo dos dueños

**Qué pasa hoy.** `AppThemeBloc` está anotado `@singleton` (`app_theme_bloc.dart:13`), el DI lo registra como singleton (`injector.config.dart:34-36`) y `App` lo obtiene con `BlocProvider(create: (_) => getIt<AppThemeBloc>())` (`app.dart:18`). `BlocProvider` es dueño del ciclo de vida: al desmontarse llama `bloc.close()` (`flutter_bloc-9.1.2/lib/src/bloc_provider.dart:129`). GetIt guarda la misma instancia para siempre y no sabe nada de `close()`.

Ahora es más grave que antes: `close()` además cancela la suscripción al stream de Drift (`app_theme_bloc.dart:47-51`). Un Bloc cerrado no solo rechaza `emit`: tampoco vuelve a escuchar la base.

**Por qué importa.** Cualquier desmontaje del árbol —hot restart en desarrollo, un rebuild que reemplace `App`, un test de widget que monte la app— deja en GetIt una instancia cerrada. El siguiente `getIt<AppThemeBloc>()` entrega un Bloc muerto que no reacciona a la base ni puede emitir. Es un fallo silencioso y difícil de diagnosticar, y bloquea la posibilidad de escribir un test de widget de la app completa.

**Opciones.**

- **A) Que el widget sea el único dueño.** Quitar `@singleton`; el auto-registro lo crea como factory y `BlocProvider` lo crea y lo cierra.
  - Costo: mínimo (borrar una anotación).
  - Contrapartida: si algo fuera del árbol necesita el Bloc, hay que pasarlo explícitamente.
- **B) Que GetIt sea el único dueño.** `BlocProvider.value(value: getIt<AppThemeBloc>())` y no cerrarlo nunca.
  - Costo: mínimo.
  - Contrapartida: el Bloc vive toda la sesión; para el tema es aceptable, pero el patrón no escala a Blocs por pantalla.
- **C) Mantener el actual.**
  - Costo: cero hoy.
  - Contrapartida: falla al desmontar `App`, y el primer test de widget lo va a exponer.

**Recomendación: A.** El contenedor que crea es el que cierra. GetIt debe proveer servicios sin estado de UI (base de datos, repositorios), no Blocs de pantalla. Esta recomendación deja de aplicar solo si el producto necesita el mismo Bloc antes de que exista el árbol de widgets, cosa que hoy no ocurre.

---

### 2.9 La documentación dejó de ser fuente de verdad y no menciona la decisión de `material_ui`

**Qué pasa hoy.** `docs/architecture.md` describe una app que ya no existe:

| Documento | Realidad |
|---|---|
| `§3` lista `presentation/cubit/{app_theme_cubit,app_theme_state}.dart` | `presentation/bloc/{app_theme_bloc,app_theme_event,app_theme_state}.dart` |
| `§4` registra `AppThemeCubit` | `AppThemeBloc` (`injector.config.dart:34-36`) |
| `§6` y `§10` mencionan `ErrorState` como desviación | `ErrorState` fue eliminado; ahora hay `core/error/` con excepciones tipadas |
| `§10` dice "`test/` vacío" | hay 3 archivos y 38 tests |
| `§7:138` dice que sin `onUpgrade` drift borra y recrea | drift lanza excepción (`migration.dart:19-24`) |
| No documenta `core/error/`, `core/l10n/error_tag_l10n.dart`, `bloc_concurrency` ni el patrón Bloc con stream | existen y son parte central del diseño |
| Solo menciona `material_ui` de pasada en la tabla de desviaciones (`§10`) | es la librería de UI de toda la app (`pubspec.yaml:15`; `go_router` 18 y `flex_color_scheme` 9 también dependen de ella) |

**Por qué importa.** El documento se declara fuente de verdad y `AGENTS.md` exige revisar el código contra él. Un desarrollador que lo siga crea la estructura anterior: un Cubit, un `ErrorState` y una migración con el modo de falla equivocado. La ausencia de una regla sobre `material_ui` es además un riesgo técnico concreto: importar `package:flutter/material.dart` en una pantalla nueva produce un `ThemeData` de otra librería, incompatible con el `MaterialApp` de `material_ui`; el síntoma sería un tema que no aplica, no un error de compilación.

**Opciones.**

- **A) Actualizar el documento en el mismo cambio que los arreglos anteriores.** Reescribir §3, §4, §6, §7 y §10; agregar una sección de errores, la regla feature → feature y la regla de imports de UI.
  - Costo: bajo (documentación).
  - Contrapartida: hay que mantenerlo; sin una revisión periódica vuelve a divergir.
- **B) Reescribirlo desde cero con el estado actual.**
  - Costo: medio.
  - Contrapartida: se pierde la memoria de las decisiones y sus porqués.
- **C) Dejarlo y corregir solo lo que falle.**
  - Costo: cero.
  - Contrapartida: el documento sigue enseñando la estructura equivocada.

**Recomendación: A.** La corrección entra en el mismo cambio que la migración y el ciclo dominio↔infraestructura, como exige el propio `AGENTS.md`. Como mínimo, tres reglas nuevas: `material_ui` es la única fuente de widgets y `ThemeData`; una feature no importa `presentation` de otra; y todo cambio de tablas sube `schemaVersion` con su `onUpgrade`.

---

## 3. Riesgos transversales

### 3.1 Tests y CI

Hay una mejora real: 38 tests cubren el mapper de excepciones, la localización de todos los tags y el flujo de error/reintento del Bloc. Falta lo que protege los datos y el camino principal:

- No hay test de esquema ni de migración. Con el snapshot desalineado de 2.1, es el test de mayor valor del proyecto.
- El test del Bloc no emite nada en el `StreamController` (`app_theme_bloc_test.dart:12-32`), así que el camino "la base emite → el Bloc cambia de estado" no se ejercita, ni tampoco la concurrencia de 2.3.
- No hay test del repositorio contra una base real (abrir, sembrar, leer, escribir).
- No hay test de widget que monte `App` y verifique el SnackBar y la acción de reintento. Ese test, además, expondría 2.8.
- No hay CI (`.github/` no existe y no hay otra configuración). `flutter analyze` y `flutter test` dependen de que alguien los corra a mano.

### 3.2 Localización

La regla de `AGENTS.md` sigue rota en la primera pantalla: `home_page.dart:44` hardcodea `'Home'`. Los ARB tienen claves muertas (`hello`, `dismiss`) y `l10n.yaml` no define `nullable-getter: false`, por lo que `context.t` necesita el `!` de `build_context.dart:5`. El test de localización verifica que cada tag tenga mensaje no vacío, pero no que los mensajes sean distintos entre sí.

### 3.3 Dependencias y configuración muertas

- `connection.dart:7` importa `package:path/path.dart`, que **no está declarado** en `pubspec.yaml`; llega como dependencia transitiva. La línea 1 del mismo archivo silencia justamente `depend_on_referenced_packages`, el lint que lo detectaría. Es una dependencia no declarada con el aviso apagado.
- `flutter_svg`, `json_annotation` y `cupertino_icons` están en `pubspec.yaml` y no se usan en `lib/` ni en `test/` (verificado por búsqueda).
- `flutter_gen` se configura en `pubspec.yaml:49-54` pero `flutter_gen_runner` no está en dev dependencies y `lib/app/gen/` no existe.
- `assets/` está vacío y se declara; `drift_schemas/` existe vacío en la raíz; `l10n_unstranslated.json` contiene `[]` y está versionado.

Cada entrada muerta es una pregunta que alguien va a investigar. En un proyecto chico cuesta confusión; en uno que va a crecer, cuesta tiempo en cada onboarding.

### 3.4 Higiene del repositorio

- `.idea/` está versionado (15+ archivos en `git ls-files`) aunque `.gitignore` lo ignora. Como los archivos ya están trackeados, cada cambio del IDE genera ruido en el diff.
- Los archivos generados (`app_database.g.dart`, `injector.config.dart`, `app_localizations*.dart`) están versionados. Es una decisión válida, pero conviene escribirla junto con la regla de no editarlos; hoy solo existe la segunda.
- `flutter analyze` reporta dos infos de `deprecated_member_use` en `app_localizations.dart:90-91` (`GlobalMaterialLocalizations` y `GlobalCupertinoLocalizations` desde `flutter_localizations`). El archivo es generado por gen-l10n, así que no se corrige a mano: o se actualiza la versión que los genera, o se documenta como ruido conocido. Lo que no conviene es normalizar warnings en el único lugar donde el equipo mira el estado del proyecto.
- Tres clases declaran el constructor sin nombre como `new` (`app.dart:26`, `home_page.dart:10`, `app_theme_bloc.dart:20`), mientras el resto usa el constructor normal (`ThemeRepositoryImpl` en `theme_repository_impl.dart:9`). Es sintaxis válida del SDK 3.14, pero la inconsistencia se lee como error en una revisión.

---

## 4. Hoja de ruta

El orden es por costo de equivocarse, no por gravedad percibida.

| Fase | Objetivo | Decisiones que requiere | Costo | Riesgo si no se hace |
|---|---|---|---|---|
| **0 · Datos** | Snapshot v1 coherente, verificación de esquema, `beforeOpen`, ruta en Application Support, CI con `analyze` + `test` | ¿Hay instalaciones con datos? ¿Se mueve el archivo o se acepta perder el tema? | Bajo-medio | La primera migración parte de una línea base falsa y no hay red que la detecte |
| **1 · Estado** | Un solo camino de escritura, arreglar el botón de guardar, serializar eventos y comprobar `emit.isDone` | ¿Se necesita previsualizar sin guardar? | Bajo | Se guarda un valor distinto del que se ve y las escrituras pueden invertirse |
| **2 · Errores** | Lectura tolerante del tema, mapeo de `StateError`, presentador global, decisión sobre `code` | ¿Error global o por pantalla? ¿Se registra `code`? | Medio | Fallos silenciosos y diagnósticos equivocados que se repiten en cada feature |
| **3 · Estructura** | Romper el ciclo dominio↔infraestructura, mover el tema a `app/`, mover `kTheme*` a la feature, regla feature → feature | ¿Tema en `app/theme/` o `core/settings/`? | Medio | Acoplamiento que crece con cada feature del roadmap |
| **4 · Documentación** | `docs/architecture.md` al día, incluida la regla de `material_ui` | Ninguna | Bajo | El documento sigue enseñando la estructura y el modo de falla equivocados |
| **5 · Higiene** | Dependencias declaradas, configuración muerta, `.idea/` fuera del repo, strings en ARB | Ninguna | Bajo | Ruido permanente y deuda que se normaliza |

**Secuencia sugerida:** 0 → 1 → 2 → 3 → 4 → 5. La fase 0 es la única que protege algo irrecuperable; la 4 debería entrar junto con el cambio que cierre la 0 y la 3, porque el propio `AGENTS.md` exige corregir el documento en el mismo cambio. La fase 5 se puede intercalar en cualquier momento porque no toca comportamiento.

---

## 5. Decisiones abiertas

Requieren criterio de producto o de equipo; el revisor no las puede tomar solo:

1. **¿Existen builds instalados con datos que importen?** Define si la fase 0 regenera la v1 o crea una v2 con `onUpgrade`, y si la base se mueve de Documents a Application Support migrando el archivo.
2. **¿Se necesita previsualizar ajustes sin guardar?** Define si el tema tiene un solo camino (opción A de 2.2) o un borrador explícito en el estado (opción B).
3. **¿Dónde vive el tema: `app/theme/` o `core/settings/`?** Define la fase 3 y si `core` puede tener estado de UI. La recomendación es `app/`, pero es una decisión de arquitectura del equipo.
4. **¿La UX de error es global o por pantalla? ¿Se conserva `code` para logs y telemetría o se elimina?** Define el alcance de la fase 2 y si `ErrorTag.framework` debe existir.
5. **¿`material_ui` es una regla permanente?** Si lo es, debe quedar escrito junto con la prohibición de `package:flutter/material.dart`; si no, hay que definir cómo conviven las dos librerías antes de que aparezca la primera pantalla nueva.

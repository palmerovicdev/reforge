# 01 · Revisión de arquitectura — ReForge

- **Fecha:** 06-12-2026 17:30
- **Alcance:** `lib/` completo (26 archivos, 736 líneas sin código generado), contrastado con `docs/architecture.md`, `pubspec.yaml`, `build.yaml` y las fuentes de `drift` 2.35.4 y `flutter_bloc` 9.1.2 en el pub-cache.
- **Estado:** revisión de solo lectura. No se modificó código de la aplicación.
- **Cómo leerlo:** cada hallazgo responde cuatro preguntas: qué pasa hoy, por qué importa, qué opciones hay y qué conviene. Las opciones incluyen su costo y su contrapartida para que la decisión sea del equipo, no del revisor.

---

## 1. Qué hace la app hoy, de punta a punta

Antes de discutir problemas conviene tener el recorrido completo en la cabeza. Hoy ReForge tiene una sola funcionalidad real: **el tema visual**. Todo el resto es andamiaje.

### Arranque e inyección de dependencias

```
main()
 └─ bootstrap()                       app/bootstrap.dart
     ├─ WidgetsFlutterBinding.ensureInitialized()
     └─ configureDependencyInjection()  → GetIt registra:
          AppDatabase         (singleton, abre SQLite al primer uso)
          ThemeRepositoryImpl (singleton, implementa ThemeRepository)
          AppThemeCubit       (singleton, recibe ThemeRepository)
 └─ runApp(App())
```

`app/di/injector.config.dart` es generado por `injectable`. El auto-registro de `build.yaml` toma cualquier clase cuyo nombre termine en `Cubit`/`Bloc` y viva en un archivo `_cubit.dart`/`_bloc.dart`.

### Montaje de la UI

```
App
 └─ MultiBlocProvider
     └─ BlocProvider(create: getIt<AppThemeCubit>())
         └─ _BuildApp
             └─ BlocBuilder<AppThemeCubit, AppThemeState>
                 └─ MaterialApp.router(theme, darkTheme, themeMode)
```

`App` es el composition root: no tiene lógica de negocio, solo arma `MaterialApp` con el tema que expone el cubit y el router.

### Flujo del tema

```
SQLite (tabla themeEntity, una sola fila con id = 1)
   │
   │  select(...).watchSingle()          ThemeRepositoryImpl
   ▼
Stream<ThemeModel>                       ThemeRepository (contrato de dominio)
   │
   │  listen(...)                       AppThemeCubit (constructor)
   ▼
AppThemeState { BaseDefaultState<ThemeModel> }
   │
   ├─ BlocBuilder  → MaterialApp (tema claro/oscuro/sistema)
   └─ HomePage     → dos botones flotantes que cambian ThemeMode
```

Cuando el usuario toca un botón:

1. `HomePage` toma el estado actual, le aplica `copyWith(themeMode: ...)` y arma un `AppThemeState` nuevo a mano.
2. Se lo pasa a `AppThemeCubit.changeTheme(...)`.
3. Si `shouldSync` es `false`, el cubit solo hace `emit()`: el cambio vive en memoria.
4. Si `shouldSync` es `true`, el cubit persiste con `ThemeRepositoryImpl.setTheme()`.
5. Drift detecta el cambio de fila, el stream vuelve a emitir y el cubit reconstruye el estado desde la base.

Ese doble camino (memoria vs base) es el origen del primer hallazgo.

---

## 2. Hallazgos explicados

### ~~2.1 El tema tiene dos dueños: la base de datos y la memoria~~

**Qué pasa hoy.** `AppThemeCubit` se suscribe al stream de Drift en su constructor (`app_theme_cubit.dart:20-24`). Al mismo tiempo, `changeTheme(..., shouldSync: false)` emite un estado que no pasó por la base (`app_theme_cubit.dart:46-48`). La UI arma ese estado completo (`home_page.dart:30-36`).

**Por qué importa.** El stream de Drift puede emitir en cualquier momento: cuando la fila cambia, cuando otra consulta toca la tabla, después de una escritura. Cada emisión **reemplaza** el estado que había en memoria. Resultado: el "preview" sin guardar desaparece sin aviso en cuanto la base emite algo, y no hay forma de saber, mirando el estado, si refleja lo guardado o un borrador. Además, la UI está haciendo de cubit: decide cómo se transforma el estado, cuando eso es responsabilidad de la capa de presentación lógica.

**Opciones.**

- **A) Un solo camino: siempre persistir.** El cubit expone `changeThemeMode(ThemeMode)`; escribe en la base y el stream confirma. La UI solo envía la intención.
  - Costo: bajo (dos métodos y dos botones menos).
  - Contrapartida: se pierde la posibilidad de "probar sin guardar". Para un ajuste de tema, nadie la necesita.
- **B) Borrador explícito.** El estado guarda `saved` y `draft` por separado; la UI muestra `draft` y el stream actualiza `saved`.
  - Costo: medio (estado más grande, reglas de merge, tests).
  - Contrapartida: solo se justifica si la UX de "previsualizar y cancelar" es un requisito real.
- **C) Dejar como está.** El botón "+" simula un preview.
  - Costo: cero hoy.
  - Contrapartida: el bug es inevitable y crece con cada lectura nueva de la base.

**Recomendación: A.** El criterio es simple: si el único efecto de un cambio es persistirlo, no hay motivo para mantener dos fuentes de verdad. B se elige solo cuando el producto pide explícitamente previsualizar sin confirmar.

**Regla derivada:** la UI envía intenciones al cubit, nunca estados completos. Un método que recibe `AppThemeState` desde un widget permite que la vista decida reglas de negocio.

---

### ~~2.2 Un cubit singleton que GetIt sigue entregando después de cerrarlo~~

**Qué pasa hoy.** `AppThemeCubit` está anotado `@singleton` (`app_theme_cubit.dart:11`) y se provee con `BlocProvider(create: (_) => getIt<AppThemeCubit>())` (`app.dart:20`). `BlocProvider` es dueño del ciclo de vida del objeto que crea: cuando se desmonta, llama `bloc.close()` (`flutter_bloc-9.1.2/lib/src/bloc_provider.dart:129`). GetIt, en cambio, guarda la referencia para siempre y no sabe nada de `close()`.

**Por qué importa.** `Cubit.close()` cancela la suscripción interna y marca el cubit como cerrado. Después de eso, cualquier `emit` lanza `StateError: Cannot emit new states after calling close`. Como GetIt devuelve la misma instancia cerrada, el próximo `getIt<AppThemeCubit>()` entrega un cubit muerto. Se dispara con hot restart, con un rebuild del árbol que desmonte `App`, o con cualquier test de widget que monte la app.

Es un problema de **propiedad**: dos contenedores creen ser dueños del mismo objeto y solo uno lo cierra.

**Opciones.**

- **A) Que el widget sea el único dueño.** Quitar `@singleton`; el auto-registro lo registra como factory y `BlocProvider` lo crea y lo cierra.
  - Costo: mínimo (borrar una anotación).
  - Contrapartida: si en el futuro algo fuera del árbol de widgets necesita el cubit, hay que pasarlo explícitamente.
- **B) Que GetIt sea el único dueño.** `BlocProvider.value(value: getIt<AppThemeCubit>())` y no cerrarlo nunca.
  - Costo: mínimo.
  - Contrapartida: el cubit vive toda la sesión (aceptable para tema), pero se acumula basura si algún día hay cubits por pantalla; además hay que recordar no cerrarlos.
- **C) Mantener el actual.** Funciona hasta que alguien desmonta `App`.
  - Costo: cero hoy.
  - Contrapartida: falla silenciosa y difícil de diagnosticar.

**Recomendación: A.** El contenedor que crea es el que cierra. GetIt debe proveer servicios sin estado de UI (base de datos, repositorios), no widgets de estado de pantalla.

---

### 2.3 ~~Una consulta que puede fallar y un error que se descarta~~

**Qué pasa hoy.** `ThemeRepositoryImpl.watchTheme()` usa `select(...).watchSingle()` (`theme_repository_impl.dart:15`). En drift, `watchSingle()` **emite un error al stream si la consulta devuelve cero filas o más de una** (`drift-2.35.4/lib/src/runtime/query_builder/statements/query.dart:165`). El cubit tiene un `onError` con el `emit` comentado y un TODO (`app_theme_cubit.dart:25-38`).

**Por qué importa.** Hoy la fila existe porque `onCreate` la siembra. Pero cualquier cosa que la borre —una migración destructiva, un usuario con la base corrupta, un experimento en desarrollo— deja el stream en error permanente, y ese error se ignora: la app sigue mostrando el tema por defecto, sin aviso, para siempre. Un fallo invisible es peor que un crash, porque nadie lo reporta.

**Opciones.**

- **A) Hacer la consulta tolerante.** `limit(1)` + `watchSingleOrNull()` y, si no hay fila, devolver los valores por defecto del dominio desde el repositorio.
  - Costo: bajo (unos pocos cambios en el repositorio).
  - Contrapartida: hay que decidir si "sin fila" es un estado válido o un error de datos; con A se trata como valores por defecto.
- **B) Mantener `watchSingle` y manejar el error de verdad.** Cablear `withError(...)` y que la UI muestre algo.
  - Costo: medio (necesita diseño de error en la UI, que hoy no existe).
  - Contrapartida: un error de infraestructura llega a la pantalla de inicio sin acción posible para el usuario.
- **C) Garantizar la fila.** Sembrar en `beforeOpen` de forma idempotente (insertar si no existe) y asumir que siempre está.
  - Costo: bajo.
  - Contrapartida: no cubre el caso "más de una fila", y depende de que la base nunca se manipule por fuera.

**Recomendación: A + C.** La fila se garantiza al abrir (`beforeOpen` idempotente) y la lectura tolera ausencia devolviendo defaults. El error de `watchSingle` deja de ser un escenario posible en lugar de un error que hay que mostrar.

---

### 2.4 ~~Migraciones: el documento dice una cosa y drift hace otra~~

**Qué pasa hoy.** `AppDatabase` define `schemaVersion => 1` y una `MigrationStrategy` con **solo `onCreate`** (`app_database.dart:19-37`). `docs/architecture.md:138` afirma que, al subir la versión, el comportamiento por defecto borra y recrea las tablas con pérdida de datos. Eso no es lo que hace drift 2.35.4.

**Qué hace drift realmente.** SQLite guarda la versión del esquema en el pragma `user_version`. Al abrir, drift compara esa versión con `schemaVersion`:

- Si la base es nueva (versión 0) → `onCreate`.
- Si la versión guardada es distinta → `onUpgrade(from, to)`.
- Sin `onUpgrade` propio, se usa `_defaultOnUpdate`, que **lanza una excepción** (`drift-2.35.4/lib/src/runtime/query_builder/migration.dart:19-24`). El borrado y recreado existe, pero es una estrategia aparte llamada `destructiveFallback`, y hay que pedirla explícitamente (`migration.dart:668`).

**Por qué importa.** El modo de falla no es "pierdo datos": es **la app no abre** para todos los que ya la tienen instalada, en el primer cambio de esquema. Como el documento es la fuente de verdad del proyecto, un revisor que confíe en él va a planificar mal ese momento. También importa porque `onCreate` siembra la fila de tema: si una migración recrea la tabla, el seed se pierde y el tema queda en default sin explicación.

**Opciones.**

- **A) Migraciones incrementales + verificación.** Agregar `onUpgrade` con los pasos de cada versión, `beforeOpen` con `PRAGMA foreign_keys = ON` y seed idempotente, y tests que abran una base vieja con el código nuevo. `drift_dev` ya genera snapshots en `lib/core/database/schemas/`, que son justamente la entrada para esos tests.
  - Costo: medio (primer test de migración, pero queda como plantilla).
  - Contrapartida: cada cambio de esquema futuro exige escribir su paso; es el precio de conservar datos.
- **B) Estrategia destructiva explícita (`destructiveFallback`).** Se declara en el código y se asume que cada cambio de esquema resetea la base.
  - Costo: mínimo.
  - Contrapartida: aceptable **solo mientras no existan usuarios con datos**; después es una decisión de producto, no técnica.
- **C) No tocar nada hasta necesitarlo.** El esquema está en 1 y no hay cambios previstos.
  - Costo: cero hoy.
  - Contrapartida: el día que llegue el cambio, la app no abre y el arreglo se hace con presión.

**Recomendación: A, con la corrección del documento en el mismo cambio.** Si el equipo decide que todavía no hay usuarios reales, B es defendible, pero debe quedar escrito como decisión consciente y con fecha de vencimiento, no como default accidental.

---

### 2.5 ~~El dominio conoce Flutter y conoce su propia infraestructura~~

**Qué pasa hoy.** `ThemeModel` (`features/theme/domain/model/theme_model.dart`) importa `material_ui`, `flex_color_scheme` y `VisualDensityType`, que vive en `features/theme/infrastructure/tables/theme_table.dart:24`. A su vez, la tabla importa el modelo para `@UseRowClass(ThemeModel)`. Hay un ciclo dominio ↔ infraestructura.

**Por qué importa.** Tres costos distintos:

1. **El dominio no se puede reutilizar fuera de Flutter.** `ThemeMode` y `VisualDensity` vienen de `dart:ui` vía Flutter; un script, un isolate sin UI o un comando de mantenimiento no pueden importar el modelo.
2. **El negocio queda atado a la versión de un paquete de UI.** `FlexScheme` es de `flex_color_scheme`: un breaking change del tema visual obliga a tocar el dominio.
3. **El grafo de dependencias deja de servir como mapa.** Si dominio e infraestructura se importan mutuamente, el ciclo compila, pero ya no se puede razonar sobre el orden de capas ni detectar violaciones reales.

**Opciones.**

- **A) Enum puro en dominio + mapper en presentación.** `VisualDensityType` pasa a `domain/model` sin `VisualDensity` (solo la variante). En presentación, una función traduce la variante al valor de Flutter. `ThemeMode` y `FlexScheme` se reemplazan por enums propios, o se aceptan como excepción documentada.
  - Costo: medio (un mapper de ~20 líneas y actualizar el seed y la tabla).
  - Contrapartida: una capa de traducción más que mantener cuando se agregue una opción nueva.
- **B) Mínimo viable: mover solo `VisualDensityType`.** Rompe el ciclo sin tocar `ThemeMode` ni `FlexScheme`.
  - Costo: bajo.
  - Contrapartida: el dominio sigue dependiendo de Flutter y del paquete de temas; la regla "dominio sin Flutter" sigue sin cumplirse.
- **C) Aceptar la excepción y documentarla.** Ya está en la tabla de desviaciones conocidas.
  - Costo: cero.
  - Contrapartida: la deuda crece cuando haya más de una feature; cada modelo nuevo copiará el patrón.

**Recomendación: B ahora, A cuando exista la segunda feature con tema.** B elimina el ciclo (que es el problema estructural real) con muy poco trabajo. A es correcta, pero hoy el costo de abstraer `FlexScheme` no se paga con ningún beneficio medible: hay una sola app y una sola pantalla que lo usa. El criterio para pasar a A es concreto: en cuanto otro paquete o capa necesite `ThemeModel`, el dominio tiene que estar limpio.

---

### 2.6 ~~¿Dónde vive el tema: feature, `app/` o `core/`?~~

**Qué pasa hoy.** El tema está modelado como feature (`features/theme/`) e incluye dominio, infraestructura y presentación. `HomePage`, que pertenece a otra feature, importa `features/theme/presentation/cubit/...` (`home_page.dart:3-4`).

**Por qué importa.** El tema no es negocio de una funcionalidad: es configuración global que tarde o temprano leen todas las pantallas. Con la regla actual (`features → app` prohibido, `core → presentation` prohibido, pero feature → feature sin definir), el camino más corto —importar el cubit ajeno— es justamente el que genera acoplamiento. Cuando existan tres features leyendo tema y ajustes, ese grafo se vuelve una maraña: cambiar el cubit rompe pantallas de features que no deberían enterarse.

**Opciones.**

- **A) Moverlo a `app/`.** El composition root ya es dueño de la configuración global de la app (`MaterialApp`, router, tema). `app/theme/` con dominio-propio, cubit y provider.
  - Costo: medio (mover archivos y actualizar imports).
  - Contrapartida: `app/` crece; hay que vigilar que no se convierta en depósito de negocio.
- **B) Moverlo a `core/settings/`.** Infraestructura compartida y sin negocio de feature, que es la definición de `core`.
  - Costo: medio.
  - Contrapartida: `core` empieza a tener estado de UI (cubit), que hoy tiene prohibido. Habría que ajustar la regla de `core → presentation`.
- **C) Dejarlo como feature y prohibir el import cruzado.** La feature expone un contrato (no su cubit) y la app lo provee.
  - Costo: medio-alto (capa de contrato nueva).
  - Contrapartida: es la opción más "pura" y también la más cara para el tamaño actual del proyecto.

**Recomendación: A.** El criterio que decide es el uso: **si más de una feature lo lee y no contiene reglas de negocio, no es una feature.** `app/` ya arma `MaterialApp` y el tema es parte de esa composición. Si el día de mañana los ajustes incluyen reglas de negocio (sincronización, perfiles, migración de preferencias), entonces sí corresponde B o una feature real con contrato.

**Regla a agregar a la documentación, con independencia de la opción:** una feature no importa `presentation` de otra feature. Si lo necesita, el problema es de ubicación, no de import.

---

### 2.7 ~~Un estado envuelto dentro de otro estado~~

**Qué pasa hoy.** `AppThemeState` tiene un único campo: `BaseDefaultState<ThemeModel>` (`app_theme_state.dart:6-16`). Para leer el tema se escribe `state.themeState.dataLastOrDef`, y para construir uno nuevo la UI usa `st.withTheme(...)`.

**Por qué importa.** Es composición donde alcanza con herencia: el wrapper agrega un `copyWith` manual, un `props` que delega y un nivel de indirección en cada lectura. Además convive con `@CopyWith()`, que genera otro `copyWith`: dos formas de hacer lo mismo en 20 líneas.

**Opciones.**

- **A) `AppThemeState extends BaseDefaultState<ThemeModel>`.** Un solo nivel, sin wrapper.
  - Costo: bajo.
  - Contrapartida: si mañana el estado necesita un segundo campo independiente (por ejemplo `isSaving`), la herencia deja de ser el molde correcto y hay que volver a componer.
- **B) Mantener el wrapper.**
  - Costo: cero.
  - Contrapartida: deuda pequeña pero permanente, y el patrón se copia al resto de las features.

**Recomendación: A ahora, B cuando el estado tenga más de un campo.** El criterio no es estético: la composición se justifica cuando hay varias piezas independientes que combinar; con una sola, solo agrega ruido.

**Nota relacionada:** `@CopyWith()` y `@copyWith` se usan indistintamente en el proyecto (`theme_model.dart:7` vs `app_theme_state.dart:5`). Unificar la forma para que el generador no sorprenda.

---

### 2.8 ~~La identidad de la fila dentro del modelo de dominio~~

**Qué pasa hoy.** `ThemeModel` incluye `id` (`theme_model.dart:22`), pero `props` lo excluye (`:27-33`): dos modelos con distinto `id` son iguales. El repositorio fuerza `kThemeId` al guardar (`app_theme_cubit.dart:55`) y el seed también (`app_database.dart:28`).

**Por qué importa.** El `id` es identidad de fila, no identidad de tema: existe porque SQLite necesita una clave. Al ponerlo en el dominio se filtran dos problemas: hay que recordar excluirlo de la igualdad, y cualquiera puede construir un `ThemeModel` con un `id` que el repositorio va a ignorar. Es un dato que parece importante y no lo es.

**Opciones.**

- **A) Sacarlo del modelo.** La tabla define el id; el repositorio siempre usa `kThemeId`.
  - Costo: bajo.
  - Contrapartida: `@UseRowClass` necesita un `id` en el modelo para mapear la columna; si se saca, hay que mover el mapeo a un `ThemeMapper` (unas 15 líneas) o usar una fila sin `id` como clave natural.
- **B) Dejarlo y documentarlo.**
  - Costo: cero.
  - Contrapartida: el modelo sigue mezclando dominio y persistencia.

**Recomendación: A cuando aparezca la segunda tabla.** Hoy `@UseRowClass` ahorra el mapper y el costo de A incluye perder ese atajo. Con una sola fila fija, el `id` es inocuo; con varias tablas, el patrón "modelo con id de fila" se vuelve confuso. Anotarlo como deuda con disparador explícito.

---

### 2.9 ~~`ErrorState` y un manejo de errores que no existe~~

**Qué pasa hoy.** `ErrorState` (`core/generics/error_state.dart`) no se usa en ningún lugar. Los dos `catch`/`onError` del cubit tienen el `emit` comentado con un TODO (`app_theme_cubit.dart:25-38`, `:56-69`). `flutter analyze` reporta un import y dos variables sin usar por ese motivo.

**Por qué importa.** Es una abstracción construida antes de tener el caso de uso: define `code` y `message`, pero las excepciones de Dart no traen `code` (de ahí el comentario `error.code` que no compilaría). Mantenerla crea la ilusión de que los errores están cubiertos y deja warnings que entrenan al equipo a ignorar el analizador.

**Opciones.**

- **A) Borrarla hasta que haya un caso real.** Cuando exista una pantalla que muestre errores, se diseña con el caso concreto.
  - Costo: bajo (borrar un archivo y limpiar imports).
  - Contrapartida: si la UX de error está a una semana, se reescribe.
- **B) Cablearla ahora.** Definir un tipo de falla del dominio (por ejemplo `ThemeFailure`) y mapear en el cubit.
  - Costo: medio (tipo de falla + UI de error + tests).
  - Contrapartida: hoy no hay dónde mostrarlo; el estado guardaría errores que nadie lee.
- **C) Dejarla comentada.**
  - Costo: cero.
  - Contrapartida: warnings permanentes y código muerto que confunde en cada revisión.

**Recomendación: A.** El criterio es YAGNI aplicado al revés de lo habitual: no construir el manejo de errores antes del primer error visible. Cuando llegue, el diseño va a salir del caso concreto (¿reintentar? ¿mostrar snackbar? ¿estado vacío?) y no de una clase genérica.

---

## 3. Riesgos transversales

Estos no se ven en un archivo puntual, pero pesan más que varios de los hallazgos anteriores.

### 3.1 No hay tests ni CI

`test/` está vacío y no existe `.github/`. `flutter_test` está en `pubspec.yaml` pero no se usa.

**Por qué importa.** La app va a guardar historial de entrenamientos: datos que el usuario no puede reconstruir. En ese contexto, el test más valioso no es el de UI sino el de migración: abrir una base con el esquema anterior y verificar que el código nuevo la lee sin perder filas. Sin CI, además, nada impide que un cambio rompa el build hasta que alguien lo note a mano.

**Opciones.**

- **A) Mínimo útil.** CI con `flutter analyze` + `flutter test`; un test de migración por cambio de esquema; un test de cubit con `bloc_test` para el flujo del tema.
  - Costo: bajo-medio (medio día la primera vez).
  - Contrapartida: hay que mantener los tests.
- **B) Solo build en CI.**
  - Costo: bajo.
  - Contrapartida: detecta que no compila, no que los datos se pierden.
- **C) Postergar hasta tener features.**
  - Costo: cero.
  - Contrapartida: cuanto más código sin tests, más caro el primer test.

**Recomendación: A.** El orden importa: primero el test de migración (protege datos), después los de cubit.

### 3.2 La regla de localización se rompe en la primera pantalla

`home_page.dart:18` hardcodea `'Home'`, mientras `AGENTS.md:27` exige agregar textos a ambos ARB y `app_en.arb` solo contiene `"hello"`.

**Por qué importa.** Una regla que la primera pantalla viola no se percibe como regla. Además, el costo de traducir crece con cada string que se agrega: hoy son dos archivos con una entrada, mañana son cientos repartidos entre código y ARB.

**Opción recomendada.** Agregar los textos al par de ARB en el mismo cambio en que se crea la pantalla, sin excepciones. El costo es de segundos; el valor es que la regla siga siendo creíble.

### ~~3.3 Configuración muerta que despista~~

- `pubspec.yaml:49-54` declara `flutter_gen` (salida en `lib/app/gen/`) pero `flutter_gen_runner` no está en dev dependencies y ese directorio no existe.
- `assets/` está vacío pero se declara en `flutter: assets:`.
- Hay dos directorios de esquema: `drift_schemas/` vacío en la raíz y el real en `lib/core/database/schemas/`.
- `connection.dart:14` define `sqlite3.tempDirectory` global como efecto colateral de abrir la base.

**Por qué importa.** Cada entrada muerta es una pregunta que alguien va a investigar: "¿por qué está esto acá?", "¿qué genera `lib/app/gen/`?". En un proyecto chico, el costo es confusión; en uno grande, es tiempo perdido en cada onboarding.

**Opción recomendada.** Borrar lo que no se usa; si se va a usar pronto, dejar un comentario con la razón y el disparador. Es trabajo de minutos y reduce ruido de forma permanente.

### 3.4 ~~La base de datos vive en Documents~~

`connection.dart:15` usa `getApplicationDocumentsDirectory()`.

**Por qué importa.** En iOS, `Documents` es el directorio de documentos del usuario: se incluye en el respaldo de iCloud y puede exponerse en Files si la app habilita compartir archivos. Una base SQLite con archivos WAL/SHM en un respaldo puede restaurarse en un estado inconsistente. `Application Support` es el lugar previsto para datos internos que la app administra.

**Opción recomendada.** `getApplicationSupportDirectory()`. Es un cambio de una línea; si ya hay instalaciones, hay que decidir si se migra el archivo o se acepta perder el estado inicial (hoy solo contiene el tema).

### ~~3.5 El tema se construye entero dentro de `build`~~

`app.dart` arma `FlexThemeData.light` y `FlexThemeData.dark` (con ~15 parámetros cada uno) dentro del `build` de `_BuildApp`.

**Por qué importa.** El composition root deja de leerse como composición y pasa a ser el lugar donde vive la configuración visual. Además se reconstruye en cada cambio de estado, aunque casi todos los parámetros son constantes.

**Opción recomendada.** Extraer `app/theme/app_theme.dart` con dos funciones puras (`light(ThemeModel)` / `dark(ThemeModel)`) o con `ThemeData` memoizado. Mejora legibilidad y permite testear el tema sin montar la app.

---

## 4. Hoja de ruta

El orden no es por gravedad percibida sino por costo de equivocarse.

| Fase | Objetivo | Decisiones que requiere | Costo | Riesgo si no se hace |
|---|---|---|---|---|
| 0 · Datos | `onUpgrade` + `beforeOpen` + ruta de la base + CI con tests | ¿Hay usuarios reales? ¿Estrategia incremental o destructiva? | Bajo-medio | La app no abre en el primer cambio de esquema |
| 1 · Defectos | Ciclo de vida del cubit, un solo camino de escritura del tema, lectura tolerante | Ninguna | Bajo | Fallas silenciosas difíciles de diagnosticar |
| 2 · Estructura | Romper el ciclo dominio↔infra, decidir ubicación del tema, simplificar el estado | ¿Tema en `app/` o `core/`? | Medio | Acoplamiento que crece con cada feature nueva |
| 3 · Higiene | l10n, configuración muerta, extracción del tema, `ErrorState` | Ninguna | Bajo | Ruido y deuda que se normaliza |

**Secuencia sugerida:** 0 → 1 → 2 → 3. La fase 0 es la única que protege algo irrecuperable; la 3 se puede intercalar en cualquier momento porque no toca comportamiento.

---

## 5. Decisiones abiertas

Estas requieren criterio de producto o de equipo; el revisor no las puede tomar solo:

1. **¿Existen usuarios con datos reales?** Define si la fase 0 necesita migración incremental o si una estrategia destructiva es aceptable por ahora (y hasta cuándo).
2. **¿El tema es configuración global o negocio de una feature?** Define si se mueve a `app/theme/`, `core/settings/` o se queda con un contrato explícito.
3. **¿Se necesita previsualizar ajustes sin guardar?** Define si el estado necesita un `draft` o si alcanza con persistir siempre.
4. **¿Cuál es la UX de error?** Define si `ErrorState` se implementa o se elimina.

Cada una tiene consecuencias directas sobre las fases 1 y 2; conviene resolverlas antes de escribir código, no durante.

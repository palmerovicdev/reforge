# Revisión de arquitectura — ReForge

- **Fecha:** 09-12-2026 20:02
- **Alcance:** `lib/` y `test/` completos, contrastados con `docs/architecture.md`, `AGENTS.md`, `pubspec.yaml`, `build.yaml`, `l10n.yaml` y las fuentes de `drift` 2.35.2 y `material_ui` 1.13.0 en el pub-cache.
- **Punto de comparación:** `HEAD d0c7802`, **con el árbol de trabajo sucio**. La revisión describe el árbol de trabajo, no `HEAD`: hay un refactor de migraciones a medias que es parte central de los hallazgos.
- **Verificación ejecutada:** `flutter analyze` sin errores (2 infos de `deprecated_member_use` en archivos generados) y `flutter test` con 38 tests aprobados.
- **Relación con las revisiones anteriores:** continúa `plans/06-12-26/revision-arquitectura-23:52.md`. La sección 1.4 compara hallazgo por hallazgo qué se cerró y qué sigue abierto.
- **Cómo leerlo:** cada hallazgo responde cuatro preguntas — qué pasa hoy con evidencia `ruta:línea`, por qué importa, qué opciones hay con su costo y su contrapartida, y qué conviene con qué criterio deja de aplicar.

---

## 2. Hallazgos explicados

### 2.3 El tema sigue teniendo dos fuentes de verdad y el botón de guardar persiste otro modo

**Qué pasa hoy.** El Bloc se suscribe al stream de Drift (`app_theme_bloc.dart:23-27`) y, al mismo tiempo, el camino de preview emite un estado que no pasó por la base (`:57-64`). Cualquier emisión del stream reemplaza ese estado con `ChangeThemeEvent(theme)` y `shouldSync = false`.

El defecto visible está en `HomePage`: los dos FAB calculan el mismo "modo siguiente" desde el estado actual (`home_page.dart:52-62` y `:67-77`).

```
estado actual: system (0)
FAB "+"   → preview de light (1), no persiste
FAB "💾"  → theme = light (1) → calcula dark (2) → persiste dark
```

Después de previsualizar, el botón de guardar persiste **el modo siguiente**, no el que el usuario está viendo. El preview tampoco puede fijarse: si la base emite por cualquier motivo, el borrador desaparece sin aviso, y no hay campo en el estado que distinga "guardado" de "borrador".

**Por qué importa.** El usuario ve un resultado y la app guarda otro. Además, la UI decide la transformación del estado (`theme.copyWith(...)`) y la envía como evento, con lo cual la capa de presentación lógica pierde la regla. Con una pantalla es un bug de dos líneas; con el roadmap completo (`tools/raw_docs/mobile-feature-inventory-roadmap.md`, 15 áreas funcionales) cada pantalla que ajuste preferencias va a copiar el patrón.

**Opciones.**

- **A) Un solo camino: siempre persistir.** El Bloc expone `setThemeMode(ThemeMode)`; escribe y el stream confirma. Se eliminan el evento de preview y uno de los dos FAB.
  - Costo: bajo (dos métodos y dos botones menos).
  - Contrapartida: no existe "probar sin guardar"; para un ajuste de tema no hace falta.
- **B) Borrador explícito en el estado.** `saved` y `draft` separados; la UI muestra `draft`, el stream actualiza `saved` y "guardar" promueve el borrador.
  - Costo: medio (estado más grande, reglas de merge, tests).
  - Contrapartida: solo se justifica si el producto pide previsualizar y cancelar.
- **C) Dejarlo como está.**
  - Costo: cero hoy.
  - Contrapartida: el bug queda, y el tercer FAB (2.9) sugiere que la pantalla además se usa como banco de pruebas.

**Recomendación: A.** El criterio es simple: si el único efecto de un cambio es persistirlo, no hay motivo para mantener dos fuentes de verdad. B pasa a ser correcta el día que exista un requisito escrito de "previsualizar sin aplicar". Regla derivada, aplicable a todas las features: la UI envía intenciones (`setThemeMode`), nunca estados completos.

---

### 2.4 La concurrencia está repartida en dos pipelines y `restartable` descarta emisiones

**Qué pasa hoy.** `ChangeThemeEvent` usa `restartable()` (`app_theme_bloc.dart:29-32`), mientras `RetryThemeSyncEvent` y `ErrorEvent` usan `sequential()` en pipelines separados (`:34-42`). `_syncTheme` espera la escritura y emite después del `await` (`:96-99`) sin comprobar `emit.isDone`. El tema pendiente de reintento vive en un campo del Bloc (`:18`, leído por `canRetryLastSync` en `:45`), no en el estado.

La documentación de `bloc_concurrency` 0.3.1 es explícita: al cancelar un handler pendiente, las emisiones posteriores se ignoran, pero la operación de E/S pendiente sigue hasta completarse, y recomienda comprobar `emit.isDone` en cada frontera asíncrona. Además, cada handler corre en su propio pipeline y no se coordina con los demás.

**Por qué importa.** Tres consecuencias concretas:

1. Dos toques rápidos en guardar producen dos `setTheme` que no se cancelan y pueden completarse en orden inverso: la base termina con el primero y el estado muestra el segundo.
2. El `emit` del handler cancelado se descarta; el estado que el usuario ve puede quedar desactualizado hasta que Drift emita.
3. Un `ErrorEvent` encolado puede ejecutarse **después** de una escritura posterior exitosa y volver a pintar un error que ya no corresponde, con la acción de reintento calculada desde `_failedTheme`, que es estado oculto.

**Opciones.**

- **A) Un solo pipeline serializado y guardas explícitas.** Unificar `ChangeThemeEvent` en `sequential()` o `droppable()`, comprobar `emit.isDone` después de cada `await` y mover `_failedTheme` al estado.
  - Costo: bajo (cambiar un transformer, dos guardas, un campo).
  - Contrapartida: serializar implica que una escritura lenta bloquea el siguiente evento; para un ajuste de tema es aceptable.
- **B) Sacar la escritura del handler.** El Bloc emite la intención, una pieza de infraestructura serializa las escrituras y el stream de la base es la única fuente de estado.
  - Costo: medio (una pieza nueva).
  - Contrapartida: más indirección para una operación trivial hoy, pero es la forma que escala cuando haya varias escrituras compitiendo.
- **C) Dejar `restartable` como está.**
  - Costo: cero.
  - Contrapartida: escrituras fuera de orden y emisiones perdidas, sin test que lo detecte (ver 3.1).

**Recomendación: A ahora, B cuando exista una segunda escritura que compita por el mismo dato.** El criterio para pasar a B es la aparición de dos operaciones que puedan solaparse sobre la misma fila. `restartable` deja de usarse porque, como dice su propia documentación, no es para eventos con resultado inmediato.

---

### 2.5 El ciclo dominio ↔ infraestructura sigue intacto y dos valores de densidad no representan lo que dicen

**Qué pasa hoy.** `ThemeModel` (`lib/app/theme/domain/model/theme_model.dart:3-6`) importa `material_ui`, `flex_color_scheme`, `infrastructure/tables/theme_table.dart` y `core/constants/theme.dart`; la tabla importa el modelo para `@UseRowClass(ThemeModel)` (`theme_table.dart:4`). El ciclo se movió de directorio con la feature; sigue igual.

Dentro de `VisualDensityType` hay dos defectos además del ciclo:

- `system` está definido como `VisualDensity.standard` (`theme_table.dart:34`). El nombre sugiere `VisualDensity.adaptivePlatformDensity`; el valor es el mismo que `standard`. Peor: `fromDensity` recorre los valores en orden y `standard` aparece primero (`:25`), así que **nunca devuelve `system`** (`:40-44`). Es un valor muerto con un nombre que induce a error.
- `spacious` combina `horizontal: VisualDensity.maximumDensity` con `vertical: VisualDensity.minimumDensity` (`:28-33`). En `material_ui` 1.13.0 esos valores son `4` y `-4` (`lib/src/theme_data.dart:1263-1264`), así que la densidad resultante es `(4, -4)`: más ancha en horizontal y más apretada en vertical. No es "espaciosa" en ningún eje de forma coherente.

**Por qué importa.** Mientras el dominio importe UI e infraestructura, no se puede usar desde un isolate, un script o un comando de mantenimiento, y el grafo deja de servir como mapa (ver 2.1). Los dos valores de densidad son defectos concretos y persistidos como texto: un usuario que elija "spacious" obtiene una densidad que no eligió. Y como el formato guardado depende de los nombres de enum de terceros (`textEnum<FlexScheme>()`, `theme_table.dart:12`), un renombre en `flex_color_scheme` deja las filas ilegibles: un breaking change de UI se convierte en migración de datos.

**Opciones.**

- **A) Enum propio en dominio, sin Flutter, más mapper en presentación.** `VisualDensityType` pasa al dominio sin `VisualDensity`; la presentación traduce a `VisualDensity`. `ThemeMode` y `FlexScheme` se reemplazan por enums propios con código estable para persistir.
  - Costo: medio-alto (mapper, cambio de formato persistido, seed, tests).
  - Contrapartida: una capa de traducción más y una migración de datos si ya hay instalaciones.
- **B) Mover solo `VisualDensityType` al dominio y corregir `system` y `spacious`.**
  - Costo: bajo.
  - Contrapartida: rompe el ciclo, pero el dominio sigue dependiendo de Flutter y de `flex_color_scheme`, y el formato persistido sigue atado a sus nombres.
- **C) Documentarlo como desviación y seguir.**
  - Costo: cero.
  - Contrapartida: el patrón se copia en cada modelo nuevo.

**Recomendación: B ahora, A cuando exista un segundo consumidor de `ThemeModel` fuera de la UI o la primera instalación con datos que importen.** B elimina el problema estructural real y los dos defectos de densidad con muy poco trabajo. A se justifica cuando el formato persistido deba sobrevivir a un cambio de `flex_color_scheme`; el criterio es la primera instalación con datos, no una preferencia estética. Al mover el enum, `core/constants/theme.dart` puede dejar de importar Flutter para definir la densidad.

---

### 2.7 La taxonomía de errores sigue con un solo consumidor y un mapeo que miente

**Qué pasa hoy.** La infraestructura de errores es la parte más elaborada del proyecto: `sealed class AppException` con subtipos (`core/error/exceptions/`), 30 tags (`core/error/error_tag.dart`) y mensajes en dos idiomas (`core/l10n/error_tag_l10n.dart`). Pero:

- **Un solo consumidor.** `mapException` se usa únicamente en `AppThemeBloc` (`app_theme_bloc.dart:26` y `:102`) y `messageFor` solo en `HomePage` (`home_page.dart:32`). `main.dart` y `bootstrap.dart` no instalan `FlutterError.onError`, `PlatformDispatcher.instance.onError` ni `runZonedGuarded`. Cualquier error fuera de esa escritura de tema —arranque, DI, routing, futuras features— no pasa por la taxonomía ni por la localización.
- **Un mapeo que miente.** `watchTheme()` usa `watchSingle()` (`theme_repository_impl.dart:15-19`). Si la consulta no devuelve exactamente una fila, drift lanza `StateError('Expected exactly one element, but got N')` (`drift-2.35.2/lib/src/utils/single_transformer.dart:41`). `mapException` no contempla `StateError` —no aparece en `core/error/`— y cae en `UnknownException` 9001. El usuario ve "Ocurrió un error inesperado" cuando en realidad falta un dato, y no hay reintento porque `canRetryLastSync` es falso.
- **Código y tag parcialmente muertos.** `code` se escribe pero no se lee en `lib/`, solo en tests. `ErrorTag.framework` existe y tiene mensaje, pero ningún mapeo lo produce.
- **La UI de error vive en una feature.** El `BlocListener` que muestra el SnackBar está en `HomePage` (`home_page.dart:19-41`); la próxima pantalla que escriba tendrá que copiar ~20 líneas o perder el aviso.
- **Trampa de `copyWith`.** `BaseState.copyWith` (`core/generics/base_state.dart:57-62`) y `BaseDefaultState.copyWith` usan `error ?? this.error`, así que no permiten limpiar el error pasando `null`; solo `withData` lo hace.

**Por qué importa.** La inversión en errores tipados no rinde si el 90 % de los errores no pasa por ella, y un mapeo incorrecto es peor que ninguno: manda al usuario y al equipo a buscar el problema donde no está. Con 15 áreas funcionales por delante, un presentador de errores por pantalla es deuda garantizada.

**Opciones.**

- **A) Cerrar el circuito completo.** Lectura tolerante (`watchSingleOrNull()` + defaults del dominio), mapeo explícito de `StateError` a un tag de datos, presentador global en `app/` que escuche errores y decida SnackBar/acción, y definir si `code` se registra en logs o se elimina.
  - Costo: medio (una pieza nueva en `app/` y ajustes en repositorio y mapper).
  - Contrapartida: el presentador global necesita una convención de "error activo" para no mostrar dos veces el mismo.
- **B) Solo corregir el mapper y la lectura.**
  - Costo: bajo.
  - Contrapartida: los errores de futuras pantallas siguen sin canal y cada una inventa su SnackBar.
- **C) Dejarlo.**
  - Costo: cero.
  - Contrapartida: `framework` y `code` quedan como decoración y el caso "falta la fila" se diagnostica mal.

**Recomendación: A, empezando por la lectura tolerante y el mapeo de `StateError`.** El criterio para el presentador global es que exista una segunda pantalla que pueda fallar; el roadmap la garantiza, y el costo hoy es una clase y un listener en el composition root. La decisión sobre `code` es de producto/observabilidad y se resuelve en la sección 5. Nota: si 2.1 termina en `core/settings/`, el presentador global deja de ser un problema de `app/` y pasa a ser una pieza más de `core`.

---

### 2.10 La documentación sigue describiendo otra app

**Qué pasa hoy.** `docs/architecture.md` se declara fuente de verdad (`:3`) y `AGENTS.md` exige revisar el código contra él, pero describe un estado anterior en al menos seis puntos:

| Documento | Realidad |
|---|---|
| `§3:85-92` lista `features/theme/...` con `presentation/cubit/{app_theme_cubit,app_theme_state}.dart` | `lib/app/theme/{domain,infrastructure,presentation/bloc}` |
| `§4:101-105` registra `AppThemeCubit` | `AppThemeBloc` (`injector.config.dart:34-36`) |
| `§3:80` menciona `core/generics/error_state.dart`; `§10:163` dice "`test/` vacío" | `ErrorState` no existe; hay `core/error/` y 38 tests |
| `§7:128` dice que la base vive "en documentos" | `connection.dart:12` usa `getApplicationSupportDirectory()` |
| `§7:138` dice que sin `onUpgrade` drift "borra y recrea las tablas" | drift lanza excepción (`migration.dart:21-26`); hoy además hay un handler vacío (2.2) |
| No documenta `core/error/`, `bloc_concurrency`, la regla de `material_ui`, la de feature → feature ni la de feature → app | existen y son centrales |

**Por qué importa.** Un desarrollador que siga el documento crea la estructura anterior: un Cubit que no existe, un `ErrorState` eliminado y una migración con el modo de falla equivocado. La ausencia de una regla sobre `material_ui` es además un riesgo técnico concreto: importar `package:flutter/material.dart` en una pantalla nueva produce un `ThemeData` de otra librería, incompatible con el `MaterialApp` de `material_ui`; el síntoma sería un tema que no aplica, no un error de compilación. La ausencia de la regla de dirección es lo que permitió que 2.1 pasara desapercibido.

**Opciones.**

- **A) Actualizar el documento en el mismo cambio que resuelva 2.1 y 2.2.** Reescribir §3, §4, §6, §7 y §10; agregar una sección de errores y las reglas de dirección de imports.
  - Costo: bajo (documentación).
  - Contrapartida: hay que mantenerlo; sin revisión periódica vuelve a divergir.
- **B) Reescribirlo desde cero con el estado actual.**
  - Costo: medio.
  - Contrapartida: se pierde la memoria de las decisiones y sus porqués.
- **C) Dejarlo y corregir solo lo que falle.**
  - Costo: cero.
  - Contrapartida: el documento sigue enseñando la estructura equivocada.

**Recomendación: A.** `AGENTS.md` ya exige corregir el documento en el mismo cambio que el código; el criterio no es nuevo, es el vigente. Como mínimo, cuatro reglas nuevas: `material_ui` es la única fuente de widgets y `ThemeData`; una feature no importa `presentation` de otra; ninguna capa importa `app/`; todo cambio de tablas sube `schemaVersion` con su `onUpgrade` probado.

---

## 3. Riesgos transversales

### 3.1 Tests y CI

Hay 38 tests aprobados en tres archivos (`test/core/error/exception_mapper_test.dart`, `test/core/error/error_tag_l10n_test.dart`, `test/features/theme/presentation/bloc/app_theme_bloc_test.dart`). Falta lo que protege los datos y el camino principal:

- **No hay test de esquema ni de migración.** Con un `onUpgrade` vacío en el árbol (2.2), es el test de mayor valor del proyecto, y el snapshot ya corregido es su línea base.
- **El test del Bloc no ejercita la base.** El `StreamController` del fake (`app_theme_bloc_test.dart:12-13`) nunca recibe datos: `controller` solo se cierra en `tearDown`. El camino "la base emite → el Bloc cambia de estado" no se prueba, ni tampoco la concurrencia de 2.4.
- **No hay test del repositorio contra una base real** (abrir, sembrar, leer, escribir).
- **No hay test de widget** que monte `App` y verifique el SnackBar y la acción de reintento. Ese test expondría además el doble `copyWith` de 2.8 y el FAB de 2.9.
- **No hay CI.** `.github/` no existe; `flutter analyze` y `flutter test` dependen de que alguien los corra a mano.
- **La ruta del test ya no refleja la del código.** `test/features/theme/...` apunta a `lib/app/theme/...`; la convención de `AGENTS.md` (`test/features/<feature>/`) y el checklist de revisión ya no se cumplen para el tema. Cuando 2.1 se resuelva, el test debe moverse con el código.

### 3.2 Localización

La regla de `AGENTS.md` sigue rota en la primera pantalla: `home_page.dart:44` hardcodea `'Home'` y `:89` hardcodea `'Some Error'`. Los ARB tienen claves muertas (`hello`, `dismiss` en `app_en.arb`) y `l10n.yaml` no define `nullable-getter: false`, por lo que `context.t` necesita el `!` de `build_context.dart:5`. El test de localización verifica que cada tag tenga mensaje no vacío, pero no que los mensajes sean distintos entre sí.

### 3.3 Dependencias y configuración muertas

- `connection.dart:1` silencia `depend_on_referenced_packages` para poder importar `package:path` (`:7`), que **no está declarado** en `pubspec.yaml`; llega como dependencia transitiva. Es una dependencia no declarada con el lint apagado.
- `flutter_svg`, `json_annotation` y `cupertino_icons` están declarados y no se usan en `lib/` ni en `test/` (verificado por búsqueda).
- `assets/` está vacío y se declara en `pubspec.yaml`; `drift_schemas/` sigue existiendo vacío en la raíz (con un directorio `app_database/` sin archivos, residuo de una generación previa); `l10n_unstranslated.json` es `{}` y está versionado.
- **Política de archivos generados inconsistente.** `flutter_gen_runner` ya está en dev dependencies y `lib/app/gen/assets.gen.dart` se generó, pero `lib/app/gen/` está **sin versionar** mientras `app_database.g.dart`, `injector.config.dart` y `app_localizations*.dart` sí se versionan. Hay que elegir una política y escribirla.

### 3.4 Higiene del repositorio

- `.idea/` está versionado (16 archivos en `git ls-files`) aunque `.gitignore` lo ignora; como ya está trackeado, cada cambio del IDE ensucia el diff. El propio árbol de trabajo lo demuestra: `.idea/libraries/Dart_Packages.xml` aparece modificado.
- `new(` aparece en tres constructores (`app.dart:26`, `home_page.dart:10`, `app_theme_bloc.dart:20`) mientras el resto usa el constructor normal; es sintaxis válida, pero se lee como inconsistencia.
- `flutter analyze` reporta dos infos de `deprecated_member_use` en `app_localizations.dart:90-91` (`GlobalMaterialLocalizations` y `GlobalCupertinoLocalizations`). El archivo es generado: o se actualiza la versión que lo genera, o se documenta como ruido conocido.
- `sqlite3.tempDirectory` se asigna como efecto colateral de abrir la base (`connection.dart:15`); configuración global desde una función que se espera pura.

---

## 4. Hoja de ruta

El orden es por costo de equivocarse, no por gravedad percibida.

| Fase | Objetivo | Decisiones que requiere | Costo | Riesgo si no se hace |
|---|---|---|---|---|
| **0 · Decisiones de ubicación** | Resolver 2.1: elegir contenedor del tema y escribir la regla de dirección resultante | ¿`core/settings` (C), volver a feature (A) o ampliar reglas (B)? | Bajo-medio | El grafo deja de servir y cada pantalla nueva copia un import prohibido |
| **1 · Datos** | Quitar el `onUpgrade` vacío, agregar `beforeOpen` y el test de esquema | Ninguna (con 2.2 resuelto) | Bajo | La primera migración abre contra un esquema viejo y falla en tiempo de ejecución |
| **2 · Estado** | Un solo camino de escritura, arreglar el botón de guardar, serializar eventos y comprobar `emit.isDone` | ¿Se necesita previsualizar sin guardar? | Bajo | Se guarda un valor distinto del que se ve y las escrituras pueden invertirse |
| **3 · Errores** | Lectura tolerante, mapeo de `StateError`, presentador global, decisión sobre `code` | ¿Error global o por pantalla? ¿Se registra `code`? | Medio | Fallos silenciosos y diagnósticos equivocados que se repiten en cada feature |
| **4 · Estructura** | Romper el ciclo dominio ↔ infraestructura, corregir densidades, aplanar el estado, mover el seed | Ninguna, si 0 ya decidió el contenedor | Medio | Acoplamiento que crece con cada feature del roadmap |
| **5 · Documentación** | `docs/architecture.md` al día, incluida la regla de `material_ui` | Ninguna | Bajo | El documento sigue enseñando estructura y modo de falla equivocados |
| **6 · Higiene** | Dependencias declaradas, configuración muerta, `.idea` fuera, `'Home'` en ARB, FAB de prueba | Ninguna | Bajo | Ruido permanente y deuda que se normaliza |

**Secuencia sugerida:** 0 → 1 → 2 → 3 → 4 → 5 → 6. La fase 0 va primero porque decide dónde quedan los archivos que las demás fases van a tocar; hacer 4 antes que 0 obliga a mover código dos veces. La fase 1 es la única que protege algo irrecuperable. La 5 entra junto con el cambio que cierre 0 y 1, porque `AGENTS.md` lo exige. La 6 se puede intercalar en cualquier momento porque no toca comportamiento.

---

## 5. Decisiones abiertas

Requieren criterio de producto o de equipo; el revisor no las puede tomar solo:

1. **¿Dónde vive el tema: `core/settings/`, `features/theme/` o `app/theme/` con reglas ampliadas?** Define la fase 0 y, con ella, si el proyecto mantiene el modelo de tres contenedores o lo flexibiliza. La recomendación es `core/settings/`.
2. **¿Existen builds instalados con datos que importen?** Define si el snapshot v1 puede seguir siendo la línea base, si el primer cambio de esquema necesita migración incremental y si la base se mueve de Documents migrando el archivo.
3. **¿Se necesita previsualizar ajustes sin guardar?** Define si el tema tiene un solo camino (A de 2.3) o un borrador explícito en el estado (B).
4. **¿La UX de error es global o por pantalla? ¿Se conserva `code` para logs y telemetría o se elimina?** Define el alcance de la fase 3 y si `ErrorTag.framework` debe existir.
5. **¿`material_ui` es una regla permanente?** Si lo es, debe quedar escrito junto con la prohibición de `package:flutter/material.dart`; si no, hay que definir cómo conviven las dos librerías antes de la primera pantalla nueva.
6. **¿Qué archivos generados se versionan?** Hoy la política es mixta (`.g.dart` sí, `lib/app/gen/` no). Definirlo evita que el próximo `build_runner` ensucie el diff de forma impredecible.

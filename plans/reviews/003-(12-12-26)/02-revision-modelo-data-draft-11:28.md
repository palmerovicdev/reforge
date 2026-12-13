# 02 · Revisión del modelo `data` / `draft` para el tema

- **Fecha:** 12-12-2026 11:28
- **Alcance:** los cambios en stage (`lib/app/theme/presentation/bloc/`, `../../lib/core/utils/generics`, eliminación de `base_default_state.dart`, `HomePage` y planes) más el cambio sin stage en `lib/app/app.dart:32`.
- **Punto de comparación:** `plans/reviews/003-(12-12-26)/01-verificacion-concurrencia-tema-10:40.md` y los hallazgos 2.3 y 2.4 de `plans/reviews/002-(09-12-26)/01-revision-arquitectura-20:02.md`.
- **Verificación ejecutada:** `flutter analyze` (3 issues: 2 infos en archivo generado y 1 warning nuevo), `flutter test` (**36 aprobados, 2 fallidos**) y tres pruebas deterministas temporales con un repositorio falso que emite por el stream después de escribir. Las pruebas temporales se ejecutaron fuera del árbol de trabajo y se eliminaron.
- **Conclusión:** la dirección es buena y resuelve los dos defectos de concurrencia verificados el 10:46, pero la forma elegida tiene un coste: usa un único campo `draft` para tres cosas distintas —vista previa, escritura en curso y destino del reintento—. Eso deja la suite en rojo, permite reintentos sin que haya fallado nada y mantiene el defecto original de "previsualizar y guardar persiste otro modo".
- **Actualización 12-12-2026 11:30:** los cambios revisados se commitearon en `e9f2a78` durante la revisión. Se corrigió `test/features/theme/presentation/bloc/app_theme_bloc_test.dart`: el fake emite por el stream al escribir, se reemplazaron dos aserciones sobre campos que dejaron de ser nullables y se retiró `expect(canRetryLastSync, isFalse)` del test de vista previa, porque el diseño actual hace que una preview llene `draft`. Resultado: `flutter test` con 38 aprobados y `flutter analyze` con solo las 2 infos del archivo generado. Queda cerrado el hallazgo 2.3 en lo que respecta a la suite; siguen abiertos 2.1 y 2.2.

---

## 1. Flujo actual de punta a punta

**Arranque y composición**

```
main() → bootstrap() → configureDependencyInjection() → App
  → MultiBlocProvider(AppThemeBloc) → BlocBuilder → MaterialApp.router(theme: dataOrDraft)
  → HomePage
```

El DI crea `AppDatabase`, `ThemeRepositoryImpl` y `AppThemeBloc` como singleton. El Bloc se suscribe a `watchTheme()` (`app_theme_bloc.dart:22-26`).

**Los tres caminos del tema**

```
Vista previa
  HomePage FAB "+" → ChangeThemeEvent(shouldSync: false) → withDraft
  → dataOrDraft → MaterialApp.router y FAB → tema visible, sin escritura

Guardado
  HomePage FAB guardar → ChangeThemeEvent(shouldSync: true) → sequential
  → _syncTheme → withDraft(persisted) → setTheme → SQLite
  → watchTheme() → SyncThemeEvent → withData → data = persistido, draft = null

Error y reintento
  catch → ErrorEvent → withError (conserva draft) → SnackBar
  → RetryThemeSyncEvent → _syncTheme(draft)
```

`BaseState<ThemeModel>` (`core/generics/base_state.dart:6-17`) define `data` como valor confirmado por la base, `draft` como valor pendiente y `dataOrDraft` como lo que ve el usuario. `withData` limpia el draft (`:19-25`), `withDraft` lo escribe y limpia el error (`:37-43`), `props` incluye los tres campos (`:51-56`). `BaseDefaultState` se eliminó y `AppThemeState` usa `BaseState` con `data: ThemeModel()` como semilla.

**Estado de los hallazgos anteriores:** el cascado de escrituras (2.1 de la verificación) quedó cerrado con `sequential()` y sin `_reverse()`, y el reintento tras un fallo (2.2) funciona cuando la base emite: con un primer guardado correcto y un segundo fallido se observa `data=light, draft=dark, error=true, retry=true`. La condición importante es "cuando la base emite": el draft se limpia solo en `SyncThemeEvent`.

---

## 2. Hallazgos explicados

### 2.1 `canRetryLastSync` significa "hay draft", no "falló una escritura"

**Qué pasa hoy.** `canRetryLastSync => state.themeState.hasDraft` (`app_theme_bloc.dart:49`). El draft se escribe en dos caminos que no son fallos: la vista previa (`:61-69`) y el inicio de toda sincronización (`:101-105`). Solo se limpia cuando llega `SyncThemeEvent` (`:115-124`), es decir, cuando la base confirma. `RetryThemeSyncEvent` toma precisamente ese draft como destino (`:90-92`).

**Evidencia.** Con una vista previa y **cero escrituras**, la prueba determinista dio `RETRY AFTER PREVIEW: true`, `WRITES: 0`. Con un guardado correcto y un stream que emite, dio `retry=false`; con el segundo guardado fallido, `retry=true`. Los dos tests fallidos del suite confirman el otro lado: `test/features/theme/presentation/bloc/app_theme_bloc_test.dart:82` y `:94` esperan `canRetryLastSync == false` y obtienen `true`, porque el fake nunca emite por el stream.

**Por qué importa.** Un `BlocListener` que muestre cualquier error ofrecerá "Reintentar" aunque el error venga del stream y el draft sea solo una vista previa: al pulsarlo se persiste un valor que el usuario nunca guardó (`home_page.dart:33-37`). Además, si el stream muere o deja de emitir, el draft nunca se limpia y la acción de reintento queda disponible para siempre. `withError` conserva el draft (`base_state.dart:27-35`) sin distinguir su origen.

**Opciones.**
[02-revision-arquitectura-23:52.md](../001-%2806-12-26%29/02-revision-arquitectura-23%3A52.md)
- **A) Separar `draft` de `pendingWrite`.** El draft pertenece a la vista previa; el destino del reintento se escribe solo en el `catch` de `_syncTheme` y se limpia al confirmar o al reintentar con éxito.
  - Costo: medio (un campo más en `BaseState`, ajustes en el Bloc y en los tests).
  - Contrapartida: dos campos con transiciones que mantener; es el precio de que "previsualizar" y "reintentar" sean conceptos distintos.
- **B) Fijar el destino del reintento únicamente en el `catch`** y no escribir draft al iniciar `_syncTheme`; la vista previa sigue usando draft.
  - Costo: bajo.
  - Contrapartida: durante una escritura en curso no hay nada que reintentar, lo cual es correcto; el origen del draft vuelve a ser ambiguo si una preview está activa al fallar.
- **C) Ajustar los tests a la semántica actual** (`canRetryLastSync` es `hasDraft`).
  - Costo: bajo.
  - Contrapartida: convierte en comportamiento esperado justo lo que el hallazgo describe; la suite deja de fallar, no el problema.

**Recomendación: A, con B como paso mínimo antes de cerrar el cambio.** El criterio es que `RetryThemeSyncEvent` es una acción destructiva sobre la única fila de la base: su destino no puede derivarse de un campo que también usa la UI para previsualizar. C es aceptable solo si el producto decide explícitamente que "borrador" y "reintento" son lo mismo; hoy no hay tal decisión escrita.

---

### 2.2 Vista previa → guardar sigue persistiendo el modo siguiente

**Qué pasa hoy.** `HomePage` calcula `theme = st.themeState.dataOrDraft` (`home_page.dart:17`). El FAB de guardar calcula `mode` como el modo siguiente a `theme.themeMode` y envía `theme.copyWith(themeMode: mode)` con `shouldSync: true` (`:68-78`). El FAB de vista previa hace lo mismo sin sincronizar (`:53-62`).

**Evidencia.** Prueba determinista reproduciendo los dos toques:

```
A SHOWN: light -> NEXT: dark
A WRITES: [dark]
A DATA:   dark
```

El usuario ve `light` y la base recibe `dark`. El hallazgo 2.3 de `plans/reviews/002-(09-12-26)/01-revision-arquitectura-20:02.md` describía exactamente este recorrido; el cambio en stage elimina esa sección del plan (`git diff --cached plans/reviews/002-(09-12-26)/...`), pero no modifica los dos FAB. Borrar el hallazgo del documento no lo resuelve.

**Por qué importa.** Es el defecto de producto más visible de los tres: la interfaz muestra un tema y se guarda otro. El nuevo modelo `draft` hacía posible arreglarlo —el guardado podría promover el draft—, pero la UI sigue haciendo el cálculo ella misma y envía un tema distinto. Con 15 áreas funcionales en el roadmap, el patrón "la UI calcula el valor y el Bloc lo persiste" se replica en cada pantalla de preferencias.

**Opciones.**

- **A) El FAB de guardar promueve el draft.** El Bloc expone una intención del tipo "guardar el borrador actual"; el evento no lleva un tema calculado por la UI.
  - Costo: bajo-medio (un evento nuevo, quitar el cálculo del FAB, un test).
  - Contrapartida: el borrador debe existir; si no hay preview, guardar el tema actual es un caso que hay que definir.
- **B) Eliminar el FAB de vista previa** y dejar un solo camino de guardado (recomendación original de 2.3).
  - Costo: bajo.
  - Contrapartida: desaparece "probar sin aplicar", hoy sin requisito escrito que lo pida.
- **C) Mantener los dos FAB con el cálculo actual.**
  - Costo: cero.
  - Contrapartida: el usuario ve un tema y se guarda otro; el borrador existe pero no se usa para guardar.

**Recomendación: B si no hay requisito escrito de previsualización; A si lo hay.** El criterio es el mismo que en 2.3: si el único efecto del cambio es persistir, no hay motivo para dos fuentes. La decisión es de producto, no técnica, y está abierta en la sección 5.

---

### 2.3 La suite quedó en rojo y el warning nuevo apunta al cambio

**Qué pasa hoy.** `flutter test` termina con **2 fallos** en `test/features/theme/presentation/bloc/app_theme_bloc_test.dart`: `a successful retry writes the theme and clears the error` (`:82`) y `a local theme change never writes nor reports an error` (`:94`). Ambos esperan `canRetryLastSync == false`. `flutter analyze` añade un warning en `:87` (`unnecessary_null_comparison`) porque `BaseState.data` dejó de ser nullable.

**Por qué importa.** El warning es cosmético; los dos fallos no lo son. La suite está intentando decir que el significado de `canRetryLastSync` cambió y que el fake ya no representa el camino real. Si se "arreglan" los tests cambiando `false` por `true`, se consolida el defecto 2.1 como comportamiento esperado.

**Opciones.**

- **A) Cambiar primero la semántica (2.1) y luego actualizar los tests** para que el fake emita por el stream, o para que el reintento sea `false` tras el éxito.
  - Costo: bajo.
  - Contrapartida: exige decidir si el fake debe simular la confirmación de la base; hoy no la simula, y por eso la suite no ve el camino real.
- **B) Actualizar el fake para que emita** y dejar los `expect` como están.
  - Costo: bajo.
  - Contrapartida: los tests siguen sin cubrir el caso "preview ⇒ reintento disponible".
- **C) Dejar los tests fallidos.**
  - Costo: cero.
  - Contrapartida: bloquea cualquier CI y oculta el estado real del cambio.

**Recomendación: A, con el fake emitiendo.** El criterio es que un test que describe la base debe emitir como la base; si el fake no emite, está probando un escenario que no existe y al mismo tiempo enmascara 2.1.

---

## 3. Riesgos transversales

- **Datos.** Sigue existiendo una sola fila de tema (`theme_repository_impl.dart:22-37`) y `onUpgrade` continúa vacío (`core/database/migrations/on_upgrade.dart:6`). Un guardado del modo equivocado (2.2) sobrescribe el único valor sin posibilidad de recuperación ni test de esquema que lo detecte.
- **Documentación.** `docs/architecture.md` quedó más desactualizado que antes: describe `AppThemeCubit` en `features/theme/presentation/cubit/` (`:92,101-105`), `BaseDefaultState` y `dataLastOrDef` (`:14,79,118-119`) y un `withTheme` que ya no existe en el Estado (`:118`). `AGENTS.md` exige corregirlo en el mismo cambio; la búsqueda de referencias confirma que esos símbolos solo sobreviven en documentos y planes, no en `lib/` ni en `test/`.
- **API compartida.** `BaseState<T>` es primitiva de `core/` y cambió de interfaz (`lastData` → `draft`, `data` pasó a ser no nullable, se eliminó `dataLastOrNull`). Hoy solo la consume el tema, pero cualquier feature nueva que copie el patrón anterior va a compilar con una semántica distinta. Conviene escribir la regla en el documento antes de la segunda feature.
- **Tests y CI.** No hay `.github/`; `flutter analyze` y `flutter test` se ejecutan a mano. Dos tests fallidos y un warning entrarían en el commit tal cual.
- **Stage mezclado.** El stage incluye también el registro de skills de `.atl/`, la eliminación del hallazgo 2.3 del plan anterior y el nuevo plan de verificación. Son unidades distintas del comportamiento del tema; separarlas facilita revisar el cambio que realmente importa.
- **Interfaz.** Permanecen los textos hardcodeados (`home_page.dart:44,89`) y el tercer FAB de demostración (`:82-98`), que dispara `RetryThemeSyncEvent` sin que haya fallado nada. Con 2.1 ese botón ahora sí puede persistir un draft.

---

## 4. Hoja de ruta

Ordenada por costo de equivocarse, no por gravedad percibida.

| Fase | Objetivo | Decisión que requiere | Costo | Riesgo si no se hace |
|---|---|---|---|---|
| **1 · Persistir lo que se ve** | El guardado promueve el draft o se elimina el preview | ¿Existe requisito escrito de previsualizar? | Bajo-medio | Se guarda un tema distinto del mostrado |
| **2 · Separar reintento de borrador** | Destino del reintento solo en `catch`; quitar `hasDraft` de `canRetryLastSync` | Ninguna | Bajo-medio | Se persiste una preview al pulsar "Reintentar" |
| **3 · Tests verdes y significativos** | Fake que emite, ajustar `expect`, cubrir preview→guardar y preview→reintento | Ninguna | Bajo | Suite roja y defectos invisibles |
| **4 · Documentar en el mismo cambio** | `docs/architecture.md`: `Bloc` en `app/theme/`, `BaseState` con `data`/`draft`, regla de `core` | Ninguna | Bajo | Incumple `AGENTS.md` y enseña la API eliminada |
| **5 · Prueba con Drift en memoria** | Abrir, sembrar, escribir y observar el stream real | Ninguna | Medio | El contrato con la base queda cubierto solo por un fake |

**Secuencia sugerida:** 1 → 2 → 3 → 4 → 5. La 1 va primero porque es la única que escribe datos equivocados; la 3 entra con las dos anteriores para fijarlas; la 4 es obligación de `AGENTS.md` y debe viajar en el mismo cambio que las modifica. La 5 puede esperar al primer cambio de esquema.

---

## 5. Decisiones abiertas

Requieren criterio de producto o de equipo; no se resuelven en esta revisión.

1. **¿Existe un requisito escrito de "previsualizar sin aplicar"?** Define si se conserva el FAB de preview con la opción A de 2.2 o se elimina con la B. Hoy no aparece en el roadmap ni en los ARB.
2. **¿"Reintentar" debe persistir un borrador de la UI o solo el valor que falló al escribir?** Define si `draft` y destino del reintento pueden compartir campo.
3. **¿Se mantiene el tercer FAB de demostración?** Genera reintentos artificiales y textos no localizados; con el modelo actual ya no es inofensivo.
4. **¿`data` representa siempre el valor confirmado por la base o puede ser optimista?** El código actual mezcla ambas: `data` se actualiza solo por `SyncThemeEvent`, pero `App` muestra `dataOrDraft`. La respuesta define si hace falta un tercer estado.
